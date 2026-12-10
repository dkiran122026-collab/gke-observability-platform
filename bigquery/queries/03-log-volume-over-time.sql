SELECT TIMESTAMP_TRUNC(timestamp, MINUTE) AS time, COUNT(*) AS log_count
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR)
GROUP BY time ORDER BY time;