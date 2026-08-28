# Grafana setup

The dashboard intentionally uses two data sources:

- BigQuery (`uid: bigquery`) for log-derived error analysis
- Prometheus (`uid: prometheus`) for Kubernetes and application metrics

Use Grafana Cloud's free plan or a local Grafana container. Install/configure the BigQuery data source, connect Prometheus to Google Cloud Managed Service for Prometheus using the documented Google Cloud authentication path, then import `dashboard.json`. Replace the dashboard's `project` constant with the GCP project ID.

If the BigQuery plugin uses a different UID, edit the two `datasource.uid` values after import. Managed Prometheus is the correct source for exact restart counts and CPU/memory; BigQuery is best for log events, errors, and latency fields emitted by the applications.
