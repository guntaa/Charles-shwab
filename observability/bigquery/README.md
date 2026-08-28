# BigQuery log analytics

Cloud Logging creates partitioned resource-specific tables in the `gke_observability` dataset because the Terraform sink sets `use_partitioned_tables = true`. Replace `PROJECT_ID` in the SQL files before running them.

Structured application fields normally appear below `jsonPayload`:

| Field | Type | Purpose |
|---|---|---|
| `timestamp` | TIMESTAMP | Log ingestion/event time |
| `resource.labels.cluster_name` | STRING | Source GKE cluster |
| `resource.labels.namespace_name` | STRING | Kubernetes namespace |
| `resource.labels.container_name` | STRING | Application/container |
| `jsonPayload.service` | STRING | `web-a` or `web-b` |
| `jsonPayload.status` | INTEGER | HTTP status code |
| `jsonPayload.latency_ms` | FLOAT | Request duration |
| `jsonPayload.request_id` | STRING | Request correlation ID |

BigQuery exported-log table names vary by monitored resource and sink configuration. First run:

```sql
SELECT table_name
FROM `PROJECT_ID.gke_observability.INFORMATION_SCHEMA.TABLES`
ORDER BY creation_time DESC;
```

The included queries target the expected `k8s_container` table. Use the discovered name if the Logging export chooses a different resource-table identifier in your project.
