# GKE Observability Platform

An end-to-end GKE observability lab covering Kubernetes application monitoring, Prometheus metrics, Grafana dashboards and GKE log analysis with BigQuery.

## Repository contents

| Path | Purpose |
|---|---|
| `source/GKE_Observability_Source.tar.gz` | Complete organized project source: Kubernetes manifests, Grafana dashboard JSON, BigQuery SQL, Terraform starter, scripts, CI workflow and implementation notes |
| `docs/GKE_Observability_Platform_Documentation.md` | Readable architecture, implementation, operations, troubleshooting, assessment and roadmap guide |

The source archive expands into the following project layout:

```text
gke-observability-platform/
├── .github/workflows/   # YAML validation workflow
├── bigquery/queries/    # Seven BigQuery log-analysis SQL examples
├── docs/                # Architecture, operations, status and assessment notes
├── experiments/         # Nginx log-exporter experiment notes
├── grafana/dashboards/  # Grafana dashboard JSON and import notes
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

- GKE Standard cluster and Nginx application deployment (two replicas).
- Application endpoint exposure through a Kubernetes Service.
- Prometheus Nginx exporter deployment and scrape configuration.
- Nginx availability, request counter and request-rate metrics.
- Grafana dashboard panels for Nginx, Kubernetes and BigQuery logs.
- BigQuery SQL examples for log-volume, severity and error analysis.
- Verification scripts and implementation / assessment documentation.

## Known gaps and safety notes

- HTTP error-rate and p50/p95/p99 latency metrics remain pending verification.
- The Nginx access-log exporter sidecar is an experiment, not a verified production component.
- Terraform is a starter scaffold, not an import of the live cluster. Review and reconcile state before running `terraform apply`.
- The sample Kubernetes Service manifest may differ from the live Service type; compare it with the cluster before applying.
- Captured endpoint addresses and date-suffixed BigQuery table names are environment-specific.
- No kubeconfig, service-account key, password, token or other credential should be committed.

## Getting started

1. Download and extract `source/GKE_Observability_Source.tar.gz`.
2. Read `docs/GKE_Observability_Platform_Documentation.md` in this repository.
3. Review the source archive's `docs/ARCHITECTURE.md`, `docs/OPERATIONS.md` and `docs/IMPLEMENTATION-STATUS.md`.
4. Review Kubernetes manifests and substitute environment-specific values before applying.
5. Follow the verification scripts and import the Grafana dashboard JSON.
6. Run the BigQuery SQL against the appropriate dataset and table names for your environment.

This repository records the implementation and assessment artefacts; it does not imply that every item in the future-state architecture is complete.
