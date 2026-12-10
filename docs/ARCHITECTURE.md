# Architecture

```mermaid
flowchart TB
 U[User] --> SVC[Nginx Service]
 SVC --> P1[Nginx Pod 1]
 SVC --> P2[Nginx Pod 2]
 P1 --> STATUS[/nginx_status]
 P2 --> STATUS
 STATUS --> EXP[Nginx Prometheus Exporter]
 EXP --> PROM[Prometheus]
 PROM --> GRAF[Grafana]
 P1 --> CL[Cloud Logging]
 P2 --> CL
 CL --> SINK[Log Router Sink]
 SINK --> BQ[BigQuery]
 BQ --> GRAF
```

Metrics: kube-prometheus-stack collects node/Kubernetes metrics. Nginx exporter scrapes the internal stub_status endpoint. Prometheus discovers the exporter through a ServiceMonitor labeled `release: monitoring`. Grafana queries Prometheus.

Logs: GKE container logs flow through Cloud Logging to BigQuery. Grafana's BigQuery data source used Workload Identity in the lab.

The standard Nginx exporter does not provide latency histograms or complete HTTP status-code metrics. Additional request-level instrumentation is required.
