SELECT severity, COUNT(*) AS log_count
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
GROUP BY severity ORDER BY log_count DESC;