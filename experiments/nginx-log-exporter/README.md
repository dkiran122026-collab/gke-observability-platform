# Experimental Nginx log exporter

This experiment is excluded from the default deployment. The live sidecar started and logged listeners on UDP 127.0.0.1:5531 and HTTP 0.0.0.0:4040. However, the filtered `/metrics` output was empty and ingestion was not confirmed.

Before relying on it:
1. Inspect full `/metrics` output.
2. Generate known 200 and 404 requests.
3. Verify Nginx access logs reach the syslog listener.
4. Confirm exporter metric names and histogram buckets for the exact image version.
5. Expose port 4040 with a ClusterIP Service.
6. Add a ServiceMonitor labeled `release: monitoring`.
7. Verify target UP and counters/histograms increase.
8. Only then create HTTP error and p50/p95/p99 panels.

The standard Nginx exporter on port 9113 is separate and verified.
