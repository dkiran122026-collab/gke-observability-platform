# Assessment mapping

| Requirement | Evidence | State |
|---|---|---|
| Working cluster and accessible app endpoint | GKE and Nginx; captured endpoint `http://173.255.118.188` | Verified in lab |
| Grafana dashboard screenshot/export | `grafana/dashboards/` | Dashboard built in lab; import/export should be validated |
| Sample BigQuery queries | `bigquery/queries/` | Query patterns verified |
| Troubleshooting scenario | `docs/OPERATIONS.md` | Documented |

CPU, memory, Pod restarts, request rate and Nginx availability panels were built. HTTP error-rate and latency percentiles remain pending.
