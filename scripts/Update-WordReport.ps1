#Requires -Version 7.3
param(
    [Parameter(Mandatory)][string]$OriginalReport,
    [string]$MarkdownReport = (Join-Path $PSScriptRoot '..\docs\PROJECT-REPORT.md'),
    [string]$OutputReport = (Join-Path $PSScriptRoot '..\docs\GKE_Observability_Project_Report _kiran.docx')
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$original = (Resolve-Path $OriginalReport).Path
$output = [IO.Path]::GetFullPath($OutputReport)
$backup = Join-Path (Split-Path $original) 'GKE_Observability_Project_Report _kiran.baseline.docx'
if (-not (Test-Path $backup)) { Copy-Item -LiteralPath $original -Destination $backup }
Copy-Item -LiteralPath $backup -Destination $output -Force
$zip = [IO.Compression.ZipFile]::Open($output, [IO.Compression.ZipArchiveMode]::Update)
try {
    $entry = $zip.GetEntry('word/document.xml')
    $reader = [IO.StreamReader]::new($entry.Open())
    try { [xml]$document = $reader.ReadToEnd() } finally { $reader.Dispose() }
    $ns = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
    $manager = [Xml.XmlNamespaceManager]::new($document.NameTable)
    $manager.AddNamespace('w', $ns)
    $body = $document.SelectSingleNode('//w:body', $manager)
    $anchor = $body.FirstChild
    function Add-Paragraph([string]$Text, [string]$Style = '') {
        $paragraph = $document.CreateElement('w', 'p', $ns)
        if ($Style) {
            $properties = $document.CreateElement('w', 'pPr', $ns)
            $styleNode = $document.CreateElement('w', 'pStyle', $ns)
            $null = $styleNode.SetAttribute('val', $ns, $Style)
            $null = $properties.AppendChild($styleNode)
            $null = $paragraph.AppendChild($properties)
        }
        $run = $document.CreateElement('w', 'r', $ns)
        $textNode = $document.CreateElement('w', 't', $ns)
        $space = $document.CreateAttribute('xml', 'space', 'http://www.w3.org/XML/1998/namespace')
        $space.Value = 'preserve'
        $null = $textNode.Attributes.Append($space)
        $textNode.InnerText = $Text
        $null = $run.AppendChild($textNode)
        $null = $paragraph.AppendChild($run)
        $null = $body.InsertBefore($paragraph, $anchor)
    }
    foreach ($line in Get-Content $MarkdownReport) {
        if ($line -match '^```') { continue }
        $text = $line -replace '\[([^\]]+)\]\([^)]+\)', '$1' -replace '\*\*', '' -replace '`', ''
        if ($text -match '^### (.*)') { Add-Paragraph $Matches[1] 'Heading2' }
        elseif ($text -match '^## (.*)') { Add-Paragraph $Matches[1] 'Heading1' }
        elseif ($text -match '^# (.*)') { Add-Paragraph $Matches[1] 'Title' }
        elseif ($text -match '^\|[- :|]+\|$') { continue }
        else { Add-Paragraph $text }
    }
    Add-Paragraph 'Historical baseline and original screenshots' 'Heading1'
    Add-Paragraph 'The following original report is retained as historical evidence. Its single-cluster scope and pending-feature statements are superseded by the verified implementation report above.'
    $entry.Delete()
    $writer = [IO.StreamWriter]::new($zip.CreateEntry('word/document.xml').Open(), [Text.UTF8Encoding]::new($false))
    try { $document.Save($writer) } finally { $writer.Dispose() }
} finally {
    $zip.Dispose()
}
$check = [IO.Compression.ZipFile]::OpenRead($output)
try {
    $reader = [IO.StreamReader]::new($check.GetEntry('word/document.xml').Open())
    try { [xml]$validated = $reader.ReadToEnd() } finally { $reader.Dispose() }
    if ($validated.get_InnerText() -notmatch 'Historical baseline and original screenshots') { throw 'Report verification failed' }
} finally { $check.Dispose() }
if ($original -ne $output) { Copy-Item -LiteralPath $output -Destination $original -Force }
Write-Output "Updated Word report and preserved baseline: $output"
