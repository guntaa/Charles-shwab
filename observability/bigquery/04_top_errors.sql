-- Most frequent application error messages with cluster context.
SELECT
  resource.labels.cluster_name AS cluster,
  JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.service') AS service,
  COALESCE(JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.message'), textPayload) AS message,
  COUNT(*) AS occurrences
FROM `PROJECT_ID.gke_observability.k8s_container`
WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)
  AND (severity IN ('ERROR', 'CRITICAL', 'ALERT', 'EMERGENCY')
       OR SAFE_CAST(JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.status') AS INT64) >= 500)
GROUP BY cluster, service, message
ORDER BY occurrences DESC
LIMIT 20;
