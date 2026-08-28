-- Request latency percentiles by service for the last 24 hours.
WITH requests AS (
  SELECT
    JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.service') AS service,
    SAFE_CAST(JSON_VALUE(TO_JSON_STRING(jsonPayload), '$.latency_ms') AS FLOAT64) AS latency_ms
  FROM `PROJECT_ID.gke_observability.k8s_container`
  WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)
)
SELECT
  service,
  APPROX_QUANTILES(latency_ms, 100)[OFFSET(50)] AS p50_ms,
  APPROX_QUANTILES(latency_ms, 100)[OFFSET(95)] AS p95_ms,
  APPROX_QUANTILES(latency_ms, 100)[OFFSET(99)] AS p99_ms
FROM requests
WHERE service IS NOT NULL AND latency_ms IS NOT NULL
GROUP BY service
ORDER BY service;
