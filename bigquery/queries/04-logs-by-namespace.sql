SELECT resource.labels.namespace_name AS namespace, COUNT(*) AS log_count
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
GROUP BY namespace ORDER BY log_count DESC;