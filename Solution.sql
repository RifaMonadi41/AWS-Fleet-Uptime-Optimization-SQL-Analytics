WITH t11 AS (
  SELECT 
    server_id,
    session_status,
    status_time AS t1,
    LEAD(status_time) OVER (
      PARTITION BY server_id 
      ORDER BY status_time ASC
    ) AS t2
  FROM server_utilization
)
SELECT 
  FLOOR(SUM(EXTRACT(EPOCH FROM (t2 - t1))) / 86400)
FROM t11
WHERE session_status = 'start'
  AND t2 IS NOT NULL;
