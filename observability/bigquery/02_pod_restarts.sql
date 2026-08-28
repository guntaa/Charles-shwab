-- Restart-related events by namespace and pod. Exported workload logs may not
-- contain the cumulative restart counter; Managed Prometheus is authoritative.
SELECT
  resource.labels.namespace_name AS namespace,
  resource.labels.pod_name AS pod,
  COUNT(*) AS restart_related_events
FROM `PROJECT_ID.gke_observability.k8s_container`
WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)
  AND REGEXP_CONTAINS(LOWER(COALESCE(textPayload, JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.message'))),
                      r'crashloopbackoff|back-off restarting|oomkilled|container restart')
GROUP BY namespace, pod
ORDER BY restart_related_events DESC;
