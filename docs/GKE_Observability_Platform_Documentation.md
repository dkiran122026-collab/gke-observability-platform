# GKE Observability Platform
## Architecture, implementation, operations and assessment guide

**Status baseline:** 10 December 2026  
**GCP project:** `compact-buckeye-517109-u1`

> This guide distinguishes implemented and verified lab features from work still in progress. Multi-region design, global load balancing, HTTP latency histograms and full Terraform automation are not represented as completed.

## 1. Executive summary

This GKE observability lab combines Kubernetes and node metrics, Nginx request metrics, Cloud Logging, BigQuery log analytics and Grafana dashboards. The project repository includes Kubernetes manifests, Prometheus ServiceMonitor configuration, a Grafana dashboard JSON template, seven BigQuery SQL examples, verification scripts, a Terraform starter and implementation notes.

## 2. Environment and verified resources

External IP addresses and date-suffixed BigQuery table names are environment-specific. Inspect the live environment before reuse.

| Component | Captured configuration |
|---|---|
| GCP project | `compact-buckeye-517109-u1` |
| GKE cluster | `gke-observability-cluster` |
| Location | `us-central1-a` |
| Node pool | `gke-observability-pool` |
| Nodes | 3 × e2-medium; 30 GB pd-standard disks captured |
| Namespaces | `monitoring`; `observability-lab` |
| Application | Nginx, 2 replicas |
| Application endpoint | `http://173.255.118.188` |
| Grafana endpoint | `http://35.222.169.126` |
| Grafana PVC | 10 GiB, `standard-rwo` |
| BigQuery | `gke_observability_logs / stderr_20261208` |
| Nginx exporter | `nginx/nginx-prometheus-exporter:1.4.2`, port 9113 |

The endpoints above are captured lab values, not guaranteed permanent addresses.

## 3. Architecture

### Metrics flow

`Nginx → /nginx_status → Nginx Prometheus Exporter → Prometheus → Grafana`

The `kube-prometheus-stack` also collects node and Kubernetes metrics. The standard Nginx exporter provides request counters and connection metrics; it does not provide a complete HTTP status breakdown or latency histograms by itself.

### Logs flow

`GKE container logs → Cloud Logging → Log Router sink → BigQuery → Grafana`

The sink `gke-logs-to-bigquery` used `resource.type="k8s_container"` and routed entries into the `gke_observability_logs` dataset. The captured table was `stderr_20261208`. Grafana's BigQuery data source was configured with Workload Identity in the lab.

## 4. Implementation and verification

### 4.1 GKE and Nginx application

A GKE Standard cluster was created in `us-central1-a`. Nginx runs with two replicas in `observability-lab`. The public lab endpoint returned HTTP 200; a deliberate `/not-found` request returned HTTP 404. The `/nginx_status` endpoint returned active connection and request counters.

### 4.2 Prometheus and Grafana

The monitoring release used `kube-prometheus-stack` chart `94.5.0`. Grafana persistence was enabled through Helm, resulting in a Bound 10 GiB PVC using `standard-rwo`. The Grafana LoadBalancer remained available at the captured external IP.

Prometheus selected ServiceMonitors across namespaces but required the label `release=monitoring`. The Nginx exporter ServiceMonitor was created with that label and its target appeared UP.

### 4.3 Verified Nginx metrics

- `nginx_up` returned `1`.
- `nginx_http_requests_total` returned a request counter.
- `rate(nginx_http_requests_total[5m])` returned request rate.
- Nginx `stub_status` returned connection counts.

### 4.4 BigQuery log analytics

Seven SQL files are included under `bigquery/queries/`: total events, severity, time series, namespace, errors by namespace, top containers and recent errors.

Example query:

```sql
SELECT
  resource.labels.namespace_name AS namespace,
  COUNT(*) AS error_count
FROM `compact-buckeye-517109-u1.gke_observability_logs.stderr_20261208`
WHERE severity IN ('ERROR', 'CRITICAL', 'ALERT', 'EMERGENCY')
GROUP BY namespace
ORDER BY error_count DESC;
```

Update project, dataset and table identifiers as new date-suffixed tables appear.

### 4.5 Grafana dashboard

Captured dashboard panels include the following:

| Panel | Data source | Captured state |
|---|---|---|
| Total Log Events | BigQuery | Created and queried |
| Logs by Severity | BigQuery | Created and queried |
| Log Volume Over Time | BigQuery | Created and queried |
| Logs by Namespace | BigQuery | Created and queried |
| Error Logs by Namespace | BigQuery | Created and queried |
| Top 10 Containers | BigQuery | Created and queried |
| Recent Error Logs | BigQuery | Created and queried |
| CPU Utilization by Node | Prometheus | Created |
| Memory Utilization by Node | Prometheus | Created |
| Pod Restarts by Namespace | Prometheus | Created |
| HTTP Requests per Second | Prometheus | Created |
| Nginx Availability | Prometheus | Created |

The dashboard JSON is included in `grafana/dashboards/`.

## 5. Application performance instrumentation — current state

An access-log exporter sidecar experiment was added. Its startup logs reported a UDP listener on `127.0.0.1:5531` and an HTTP metrics listener on `0.0.0.0:4040`. However, the filtered `/metrics` output was empty. Full metrics output and syslog ingestion were not validated. Prometheus scraping of this sidecar is not complete.

**HTTP 4xx/5xx rates and p50/p95/p99 latency remain pending.**

Recommended next steps:

1. Inspect the full `/metrics` output without filtering.
2. Confirm Nginx access logs are emitted and reach the sidecar.
3. Confirm exact metric names and histogram buckets for the deployed exporter version.
4. Expose port 4040 with an internal ClusterIP Service and add a ServiceMonitor labeled `release=monitoring`.
5. Create error-rate and latency panels only after counters and histograms are verified in Prometheus.

## 6. Troubleshooting scenario: Prometheus target missing

**Symptom:** The Nginx exporter Service and endpoint existed, but Prometheus did not show the target.

**Diagnosis:** The ServiceMonitor was missing. Prometheus selected ServiceMonitors labeled `release=monitoring` across namespaces.

**Resolution:** Create the ServiceMonitor in `observability-lab` with that label and a selector matching `app=nginx-exporter`. The target then appeared UP.

Useful checks:

```bash
kubectl get servicemonitor -n observability-lab
kubectl get svc,endpoints nginx-exporter -n observability-lab
```

## 7. Assessment mapping

| Assessment deliverable | Evidence | Status |
|---|---|---|
| Working cluster and accessible app endpoint | GKE and Nginx endpoint | Verified in lab |
| Grafana dashboard screenshot/export | Dashboard panels built; JSON template included | Validate import/export |
| Sample BigQuery queries | `bigquery/queries/` | Verified query patterns |
| Troubleshooting scenario | `docs/OPERATIONS.md` | Documented |

## 8. Remaining roadmap

| Priority | Work | Status |
|---|---|---|
| P0 | Validate access-log exporter ingestion and metrics | In progress |
| P0 | Expose sidecar metrics to Prometheus | Pending |
| P0 | HTTP error rate and p50/p95/p99 panels | Pending |
| P1 | Expand control-plane/audit log coverage | Pending |
| P1 | Second app, probes, HPA and autoscaling | Pending |
| P2 | VPC segmentation, HTTPS LB, DNS, Cloud Armor | Pending |
| P2 | Secondary region and disaster recovery | Pending |
| P2 | Terraform import and full IaC management | Pending |
| P2 | Secret Manager, Binary Authorization, Trace/Profiler | Pending |

## 9. Security and cost notes

- LoadBalancer services, GKE nodes/disks, Cloud Logging ingestion and BigQuery queries can incur charges.
- Keep metrics endpoints internal; do not expose exporter ports publicly.
- Use Workload Identity rather than long-lived JSON keys.
- Preserve the Grafana PVC; deleting it can remove persisted data.
- Terraform files are starter resources, not a safe apply-ready import of the live cluster.
- The lab Grafana endpoint used HTTP; production requires HTTPS, access control and network restrictions.
- Never commit kubeconfig, service-account keys, passwords, Terraform state or secret tfvars.

## 10. Repository layout

The complete source package is in `source/GKE_Observability_Source.tar.gz`. It contains:

```text
.github/workflows/       YAML validation workflow
bigquery/queries/        Seven BigQuery log analysis SQL examples
docs/                    Architecture, status, operations and assessment notes
experiments/             Unverified Nginx log-exporter experiment
grafana/dashboards/      Grafana dashboard JSON and import notes
kubernetes/              Namespaces, Nginx app, exporter and ServiceMonitor
scripts/                 Cluster and Nginx metrics verification
terraform/               Terraform starter scaffold
```

The Terraform scaffold is not an import of the live cluster. Review and reconcile state before any `terraform apply`. Sample Kubernetes Service type may differ from the live Service; compare before applying.
