# AWS-Fleet-Uptime-Optimization-SQL-Analytics
Built an optimized SQL solution to calculate full-day server uptime across AWS infrastructure by pairing fragmented start/stop logs using window functions. Delivered a fleet-wide utilization metric to support cost optimization and capacity planning.

📌 Problem
Amazon Web Services (AWS) needs to optimize server fleet usage. Given a log of server start and stop events, calculate the total uptime of the entire server fleet in full days.
Assumptions:
•	Each server may start and stop multiple times
•	Total uptime = sum of all individual server session durations
________________________________________
🗂️ Schema
server_utilization
Column Name	Type
server_id	integer
status_time	timestamp
session_status	string ('start', 'stop')
________________________________________
💡 Example
Input:
server_id	status_time	session_status
1	08/02/2022 10:00:00	start
1	08/04/2022 10:00:00	stop
2	08/17/2022 10:00:00	start
2	08/24/2022 10:00:00	stop
Output:
total_uptime_days
21
________________________________________
✅ Solution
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
________________________________________
🧠 Approach & Techniques
Step 1 — Pair each start event with its corresponding stop time using LEAD() The LEAD() window function retrieves the next status_time within the same server_id partition. Since events are ordered chronologically, a start event's next row is always its stop — giving us the session end time directly.
Step 2 — Calculate duration in seconds using EPOCH EXTRACT(EPOCH FROM (t2 - t1)) converts the timestamp difference into total seconds. This avoids manually handling hours, minutes, and seconds.
Step 3 — Convert to full days Dividing total seconds by 86400 (60 × 60 × 24) gives days. FLOOR() truncates to whole days as required.
Step 4 — Filter to start rows only Filtering WHERE session_status = 'start' ensures only valid start→stop pairs are summed, ignoring stop rows which would produce incorrect intervals.
Key techniques used:
•	LEAD() window function with PARTITION BY
•	EXTRACT(EPOCH FROM ...) for precise timestamp arithmetic
•	FLOOR() for full-day truncation
•	CTE for clean separation of logic
________________________________________
📊 Business Insight
This query is the foundation of infrastructure cost optimization — by accurately measuring total fleet uptime, engineering and finance teams can calculate exact server costs, identify idle capacity, and make data-backed scaling decisions.
________________________________________
Source: DataLemur · AWS Fleet Uptime Optimization - https://datalemur.com/questions/total-utilization-time
