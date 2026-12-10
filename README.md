# GKE Observability Platform

An end-to-end learning and implementation project for Kubernetes application monitoring, Prometheus metrics, Grafana dashboards, and GKE log analysis with BigQuery.

## Repository contents

| Path | Purpose |
|---|---|
| `source/gke-observability-platform.zip` | Complete structured source package, including Kubernetes manifests, Grafana dashboard JSON, BigQuery SQL, Terraform starter, scripts, CI workflow, and implementation notes |
| `docs/GKE_Observability_Platform_Documentation.docx` | Word documentation deliverable |

The source archive expands into the following project layout:

```text
gke-observability-platform/
├── .github/workflows/   # YAML validation workflow
├── bigquery/queries/    # Log analysis SQL
├── docs/                # Architecture, operations, status and assessment mapping
├── experiments/         # Nginx log-exporter experiment notes
├── grafana/dashboards/  # Dashboard JSON and import notes
├── kubernetes/          # Namespaces, Nginx app, exporter and ServiceMonitor
├── scripts/             # Cluster and metrics verification scripts
└── terraform/           # Infrastructure starter and variables
```

## Environment documented

- Google Cloud project: `compact-buckeye-517109-u1`
- GKE cluster: `gke-observability-cluster`
- Location: `us-central1-a`
- Application namespace: `observability-lab`
- Monitoring namespace: `monitoring`
- BigQuery dataset: `gke_observability_logs`

## Implemented and verified

- GKE cluster and Nginx application deployment.
- Application endpoint exposure through a Kubernetes Service.
- Prometheus Nginx exporter deployment and scrape configuration.
- Grafana dashboard starter for Nginx / cluster observability.
- BigQuery SQL examples for log-volume and error analysis.
- Verification scripts and implementation / assessment documentation.

## Known gaps and safety notes

- HTTP error-rate and p50/p95/p99 latency metrics remain pending verification.
- The Nginx log-exporter sidecar is an experiment, not a verified production component.
- Terraform is a starter scaffold, not an import of the live cluster. Review and reconcile state before running `terraform apply`.
- The sample Kubernetes Service manifest may differ from the live Service type; compare it with the cluster before applying.
- No kubeconfig, service-account key, password, token, or other credential should be committed.

## Getting started

1. Download `source/gke-observability-platform.zip` and extract it.
2. Read `docs/ARCHITECTURE.md`, `docs/OPERATIONS.md`, and `docs/IMPLEMENTATION-STATUS.md`.
3. Review the Kubernetes manifests and substitute environment-specific values before applying.
4. Follow the verification scripts and import the Grafana dashboard JSON.
5. Run the BigQuery SQL against the appropriate dataset and table names for your environment.

This repository records the implementation and assessment artefacts; it does not imply that every item in the future-state architecture is complete.
