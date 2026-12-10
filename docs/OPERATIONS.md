# Operations and troubleshooting

## Connect
```bash
gcloud config set project compact-buckeye-517109-u1
gcloud container clusters get-credentials gke-observability-cluster --zone us-central1-a --project compact-buckeye-517109-u1
kubectl get nodes
```

## Check workloads
```bash
kubectl get pods -n monitoring
kubectl get pods,svc -n observability-lab
kubectl get pvc -n monitoring
```

## Prometheus
```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
```
Useful queries:
```promql
up
nginx_up
nginx_http_requests_total
rate(nginx_http_requests_total[5m])
100 * (1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])))
100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)
sum by (namespace) (increase(kube_pod_container_status_restarts_total[1h]))
```

## Troubleshooting scenario: exporter target missing
The exporter Service existed and had endpoint `10.20.1.9:9113`, but no target appeared. Diagnosis showed ServiceMonitor was missing. Prometheus selected ServiceMonitors with label `release: monitoring` across namespaces. Creating the ServiceMonitor in `observability-lab` with that label made the target appear UP.

## Experimental access-log exporter
The sidecar reported UDP 127.0.0.1:5531 and HTTP 0.0.0.0:4040 listeners, but metric ingestion was not verified. Inspect the full `/metrics` response, confirm access log delivery, confirm metric names and histogram buckets, then add ClusterIP Service and ServiceMonitor. Do not create error/latency panels until real metrics are visible.
