#Requires -Version 7.3
param(
    [string]$ProjectId = 'compact-buckeye-517109-u1',
    [Parameter(Mandatory)][string]$GlobalIp
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$evidence = Join-Path $PSScriptRoot '..\docs\evidence'
$null = New-Item -ItemType Directory -Path $evidence -Force
$checks = @()
foreach ($cluster in @(
    @{ Name = 'gke-observability-cluster'; Zone = 'us-central1-a' },
    @{ Name = 'gke-observability-secondary'; Zone = 'us-east1-b' }
)) {
    $context = "gke_${ProjectId}_$($cluster.Zone)_$($cluster.Name)"
    $nodes = kubectl --context=$context get nodes -o json | ConvertFrom-Json
    if (@($nodes.items | Where-Object { @($_.status.conditions | Where-Object { $_.type -eq 'Ready' -and $_.status -eq 'True' }).Count -ne 1 }).Count -gt 0) {
        throw "Unready nodes in $($cluster.Name)"
    }
    $apps = kubectl --context=$context get deployment nginx-app app-b -n observability-lab -o json | ConvertFrom-Json
    foreach ($app in $apps.items) {
        if ($app.status.availableReplicas -lt 2 -or $app.status.updatedReplicas -ne $app.spec.replicas) {
            throw "$($cluster.Name)/$($app.metadata.name) is not fully available with multiple replicas"
        }
    }
    $hpas = kubectl --context=$context get hpa -n observability-lab -o json | ConvertFrom-Json
    if ($hpas.items.Count -ne 2) { throw "Expected two HPAs in $($cluster.Name)" }
    foreach ($hpa in $hpas.items) {
        if (@($hpa.status.conditions | Where-Object { $_.type -eq 'ScalingActive' -and $_.status -eq 'True' }).Count -ne 1) {
            throw "HPA metrics inactive for $($hpa.metadata.name) in $($cluster.Name)"
        }
    }
    $checks += @{ cluster = $cluster.Name; readyNodes = $nodes.items.Count; applications = @($apps.items | ForEach-Object { @{ name = $_.metadata.name; available = $_.status.availableReplicas } }); activeHpas = $hpas.items.Count }
}
$http = foreach ($app in @('a', 'b')) {
    $response = Invoke-WebRequest "http://$GlobalIp/app-$app" -TimeoutSec 20
    if ($response.StatusCode -ne 200 -or "$($response.Headers['X-Application'])" -ne "app-$app") {
        throw "Global routing did not return application $app"
    }
    @{ application = "app-$app"; status = $response.StatusCode; backendPod = "$($response.Headers['X-Backend-Pod'])" }
}
$queries = foreach ($file in Get-ChildItem (Join-Path $PSScriptRoot '..\bigquery\queries\*.sql')) {
    $rows = @(Get-Content $file.FullName -Raw | bq --project_id=$ProjectId --location=US query --use_legacy_sql=false --format=json --maximum_bytes_billed=1073741824 | ConvertFrom-Json)
    if ($rows.Count -eq 0) { throw "No sample results for $($file.Name)" }
    @{ query = $file.Name; rows = $rows.Count; sample = @($rows | Select-Object -First 4) }
}
[ordered]@{ verifiedAt = [DateTimeOffset]::UtcNow.ToString('o'); clusters = $checks; globalEndpoint = "http://$GlobalIp"; routes = @($http); bigQuery = @($queries) } |
    ConvertTo-Json -Depth 20 | Set-Content (Join-Path $evidence 'platform-verification.json') -Encoding utf8
Write-Output 'All cluster, route, HPA and BigQuery checks passed.'
