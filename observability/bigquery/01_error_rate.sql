-- Application error percentage per five-minute window and service.
SELECT
  TIMESTAMP_BUCKET(timestamp, INTERVAL 5 MINUTE) AS window_start,
  JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.service') AS service,
  COUNTIF(SAFE_CAST(JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.status') AS INT64) >= 500) AS errors,
  COUNT(*) AS requests,
  ROUND(100 * SAFE_DIVIDE(
    COUNTIF(SAFE_CAST(JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.status') AS INT64) >= 500),
    COUNT(*)
  ), 2) AS error_rate_pct
FROM `PROJECT_ID.gke_observability.k8s_container`
WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)
  AND JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.service') IN ('web-a', 'web-b')
GROUP BY window_start, service
ORDER BY window_start DESC, service;
