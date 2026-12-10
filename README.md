# GKE Observability Platform

Two GKE Standard clusters, two replicated web applications, global HTTP routing,
Prometheus/Grafana, Cloud Logging and BigQuery in project
`compact-buckeye-517109-u1`.

## Assessment endpoints

- Application A: http://34.36.165.103/app-a
- Application B: http://34.36.165.103/app-b
- Grafana: http://35.222.169.126/d/gke-platform-assessment
- Original Nginx endpoint, preserved: http://173.255.118.188

These are billable lab resources, not production endpoints. HTTPS awaits a
domain under your control. Cloud Armor is configurable but disabled because the
project's `SECURITY_POLICIES` quota is zero.

## Documentation and evidence

- [Project report](docs/PROJECT-REPORT.md): architecture, decisions, assessment
  coverage, verification and explicit exceptions.
- [Updated Word report](<docs/GKE_Observability_Project_Report _kiran.docx>).
- [Setup](docs/SETUP.md) and [operations](docs/OPERATIONS.md).
- [Architecture diagram](docs/ARCHITECTURE.md).
- [Runtime verification results](docs/evidence/).
- [Dashboard export](grafana/dashboards/gke-observability-dashboard.json).
- [Nine BigQuery queries](bigquery/queries/).
- [Terraform and state instructions](terraform/README.md).

The Word report retains the original screenshots as historical evidence after
the current implementation report. Its original single-cluster description is
not the current architecture.

## Components

| Component | Location |
|---|---|
| Storefront and catalog source, tests and Cloud Build | `apps/web/` |
| Primary manifests and secondary overlay | `kubernetes/` |
| VPC, clusters, NAT, IAM, logging and image registry | `terraform/` |
| Cross-cluster NEG load balancing, optional TLS/WAF, uptime | `terraform/edge/` |
| Deployment, dashboard publication and verification | `scripts/` |

Use explicit project IDs and Kubernetes contexts. Never apply the Terraform to
an existing environment without its remote state and a reviewed plan. Do not
reinstall or upgrade the existing monitoring release with fresh-install values.
Never commit credentials, Terraform state or secret values.
