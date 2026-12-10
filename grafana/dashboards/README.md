# Grafana dashboard

The JSON includes the verified Prometheus infrastructure/application panels. BigQuery panel SQL is supplied separately in `bigquery/queries/` because Grafana BigQuery plugin datasource UIDs and panel query JSON are plugin/version-specific. Import this JSON, select your Prometheus datasource, and add/import the seven BigQuery queries using your configured BigQuery datasource. Do not assume datasource UIDs are portable across Grafana instances.
