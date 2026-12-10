# Implementation status — captured 10 December 2026

## Verified
- GKE Standard cluster `gke-observability-cluster` in `us-central1-a`.
- Nginx app with two replicas; external endpoint returned HTTP 200; `/not-found` returned 404.
- Nginx `/nginx_status` returned connection counters.
- `nginx-prometheus-exporter:1.4.2` deployed on port 9113.
- ServiceMonitor labeled `release: monitoring` discovered; target observed UP.
- Prometheus queries returned `nginx_http_requests_total`, `nginx_up`, and request rate.
- Grafana PVC Bound, 10Gi, `standard-rwo`; Grafana LoadBalancer IP observed.
- BigQuery dataset and captured table queried from Grafana; seven BigQuery panels created.
- CPU, memory, Pod restarts, HTTP request rate and Nginx availability panels created/configured.

## In progress / not verified
- Access-log exporter sidecar started and reported UDP 127.0.0.1:5531 and HTTP 0.0.0.0:4040 listeners.
- The attempted filtered `/metrics` output was empty. Full metrics output and syslog ingestion were not verified.
- Prometheus scraping of that sidecar is not complete.
- HTTP 4xx/5xx rates and p50/p95/p99 latency are pending.

## Not implemented in captured lab
Second app, HPA/autoscaler validation, global HTTPS load balancer, DNS/TLS/Cloud Armor, second regional cluster/DR, full VPC segmentation, full Terraform import, Secret Manager/Binary Authorization, Cloud Trace/Profiler/Error Reporting, expanded control-plane/audit log coverage.

## Caution
The repository app Service defaults to ClusterIP; the live lab Service was LoadBalancer. Reconcile before applying to the existing cluster. External IPs and date-suffixed BigQuery table names are environment-specific.
