# Cloud Logging to BigQuery

Captured lab sink: `gke-logs-to-bigquery`; filter: `resource.type="k8s_container"`.
Dataset: `compact-buckeye-517109-u1.gke_observability_logs`.
Captured table: `stderr_20261208` (date-suffixed; inspect current tables before querying).

```bash
gcloud logging sinks describe gke-logs-to-bigquery --project=compact-buckeye-517109-u1
bq ls compact-buckeye-517109-u1:gke_observability_logs
```
Review ingestion cost before broadening filters to control-plane or audit logs.
