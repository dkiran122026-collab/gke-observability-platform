# GKE Observability Platform

GitHub-ready repository for a GKE observability lab combining Kubernetes metrics, Nginx metrics, Cloud Logging, BigQuery and Grafana.

> **Status discipline:** Verified lab functionality is separated from unfinished work. The Nginx access-log exporter sidecar experiment is NOT yet validated end-to-end. HTTP 4xx/5xx rates and p50/p95/p99 latency remain pending.

## Captured environment
- GCP project: `compact-buckeye-517109-u1`
- GKE cluster: `gke-observability-cluster`, zone `us-central1-a`
- Namespaces: `monitoring`, `observability-lab`
- Nginx: 2 replicas; lab LoadBalancer IP `173.255.118.188`
- Grafana: lab LoadBalancer IP `35.222.169.126`
- Grafana PVC: 10Gi, `standard-rwo`
- BigQuery dataset/table: `gke_observability_logs` / `stderr_20261208`
- Nginx Prometheus exporter: `nginx/nginx-prometheus-exporter:1.4.2`

## Layout
- `kubernetes/`: namespaces, Nginx app/exporter and ServiceMonitor manifests
- `grafana/dashboards/`: dashboard JSON import template
- `bigquery/queries/`: seven BigQuery log-analysis queries
- `terraform/`: cautious starter, not an import of the live environment
- `scripts/`: verification helpers
- `docs/`: architecture, status, operations and assessment mapping
- `experiments/`: unfinished access-log exporter experiment

## Quick start
```bash
gcloud config set project compact-buckeye-517109-u1
gcloud container clusters get-credentials gke-observability-cluster \
  --zone us-central1-a --project compact-buckeye-517109-u1
kubectl apply -f kubernetes/namespaces/observability-lab.yaml
kubectl apply -f kubernetes/app/
kubectl apply -f kubernetes/monitoring/nginx-exporter-servicemonitor.yaml
```
**Caution:** The app Service manifest defaults to ClusterIP. The existing live lab Service was LoadBalancer. Review/reconcile before applying to the existing cluster. Do not blindly install or upgrade Helm over an existing release.

Import `grafana/dashboards/gke-observability-dashboard.json` through Grafana → Dashboards → Import. Select the actual Prometheus and BigQuery data sources. BigQuery table names are date-suffixed and must be updated as needed.

## Safety and cost
LoadBalancers, GKE nodes/disks, Cloud Logging ingestion and BigQuery queries can incur charges. Do not expose `/nginx_status` or metrics ports publicly. Never commit credentials, kubeconfigs, service-account keys or Terraform state.
