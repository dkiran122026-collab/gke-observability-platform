SELECT resource.labels.namespace_name AS namespace, COUNT(*) AS error_count
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
WHERE severity IN ('ERROR','CRITICAL','ALERT','EMERGENCY')
GROUP BY namespace ORDER BY error_count DESC;