SELECT timestamp, severity,
       resource.labels.namespace_name AS namespace,
       resource.labels.container_name AS container, textPayload
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
WHERE severity IN ('ERROR','CRITICAL','ALERT','EMERGENCY')
ORDER BY timestamp DESC LIMIT 50;