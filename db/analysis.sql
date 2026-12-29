-- ============================================================================
-- RailCast: SQL analysis of the runs data
-- Works on the tables in db/schema.sql (Supabase / Postgres) and on SQLite.
--   Supabase: SQL Editor -> paste one query -> Run
--   Locally:  python3 db/run_analysis.py
-- NOTE: runs is SIMULATED data (see README section 8). These results describe
-- the simulation, not real Indian Railways performance.
-- "Added delay" = delay at this station minus delay at the previous station.
-- ============================================================================

-- Q1. Which train types run latest?
-- Concepts: JOIN, GROUP BY, CASE inside an aggregate
SELECT t.type,
       COUNT(*) AS arrivals,
       ROUND(CAST(AVG(r.delay_min) AS NUMERIC), 1) AS avg_delay,
       ROUND(100.0 * SUM(CASE WHEN r.delay_min > 15 THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_over_15_pct
FROM runs r
JOIN trains t ON t.train_no = r.train_no
WHERE r.station_seq > 1
GROUP BY t.type
ORDER BY avg_delay DESC;

-- Q2. Which sections add the most delay?
-- Concepts: joining the same table twice, HAVING
SELECT a.code AS from_station,
       b.code AS to_station,
       COUNT(*) AS arrivals,
       ROUND(CAST(AVG(r.delay_min - r.prev_station_delay_min) AS NUMERIC), 1) AS added_delay
FROM runs r
JOIN stations b ON b.train_no = r.train_no AND b.seq = r.station_seq
JOIN stations a ON a.train_no = r.train_no AND a.seq = r.station_seq - 1
GROUP BY a.code, b.code
HAVING COUNT(*) >= 90
ORDER BY added_delay DESC, from_station, to_station
LIMIT 10;

-- Q3. Does congestion add delay? Split arrivals into four equal groups.
-- Concepts: CTE, NTILE() window function
WITH grouped AS (
    SELECT section_congestion_idx AS congestion,
           delay_min - prev_station_delay_min AS added_delay,
           NTILE(4) OVER (ORDER BY section_congestion_idx, id) AS quartile
    FROM runs
    WHERE station_seq > 1
)
SELECT quartile,
       COUNT(*) AS arrivals,
       ROUND(CAST(AVG(congestion) AS NUMERIC), 2) AS avg_congestion,
       ROUND(CAST(AVG(added_delay) AS NUMERIC), 2) AS added_delay
FROM grouped
GROUP BY quartile
ORDER BY quartile;

-- Q4. How do weather and speed restrictions combine?
-- Concepts: grouping by a CASE expression
SELECT weather_flag,
       CASE WHEN speed_restriction_km > 0 THEN 'yes' ELSE 'no' END AS speed_restriction,
       COUNT(*) AS arrivals,
       ROUND(CAST(AVG(delay_min - prev_station_delay_min) AS NUMERIC), 2) AS added_delay
FROM runs
WHERE station_seq > 1
GROUP BY weather_flag, CASE WHEN speed_restriction_km > 0 THEN 'yes' ELSE 'no' END
ORDER BY added_delay DESC;

-- Q5. Which train of each type arrives latest at its final station?
-- Concepts: chained CTEs, ROW_NUMBER() with PARTITION BY
WITH last_stop AS (
    SELECT train_no, MAX(seq) AS last_seq
    FROM stations
    GROUP BY train_no
),
final_delay AS (
    SELECT r.train_no, AVG(r.delay_min) AS avg_final_delay
    FROM runs r
    JOIN last_stop l ON l.train_no = r.train_no AND l.last_seq = r.station_seq
    GROUP BY r.train_no
),
ranked AS (
    SELECT t.type, f.train_no, t.name, f.avg_final_delay,
           ROW_NUMBER() OVER (PARTITION BY t.type ORDER BY f.avg_final_delay DESC, f.train_no) AS rn
    FROM final_delay f
    JOIN trains t ON t.train_no = f.train_no
)
SELECT type, train_no, name,
       ROUND(CAST(avg_final_delay AS NUMERIC), 1) AS avg_final_delay
FROM ranked
WHERE rn = 1
ORDER BY avg_final_delay DESC;

-- Q6. How does average delay change month to month?
-- Concepts: LAG() window function. August is a partial month.
WITH monthly AS (
    SELECT month, COUNT(DISTINCT run_date) AS days, AVG(delay_min) AS avg_delay
    FROM runs
    WHERE station_seq > 1
    GROUP BY month
)
SELECT month, days,
       ROUND(CAST(avg_delay AS NUMERIC), 1) AS avg_delay,
       ROUND(CAST(avg_delay - LAG(avg_delay) OVER (ORDER BY month) AS NUMERIC), 1) AS change_from_prev
FROM monthly
ORDER BY month;

-- Q7. How often do trains 20+ minutes late at mid-route finish within 15 minutes?
-- Concepts: self-join on runs, integer division
WITH last_stop AS (
    SELECT train_no, MAX(seq) AS last_seq
    FROM stations
    GROUP BY train_no
),
journeys AS (
    SELECT m.train_no, m.run_date,
           m.delay_min AS mid_delay,
           e.delay_min AS final_delay
    FROM last_stop l
    JOIN runs m ON m.train_no = l.train_no AND m.station_seq = (l.last_seq + 1) / 2
    JOIN runs e ON e.train_no = m.train_no AND e.run_date = m.run_date AND e.station_seq = l.last_seq
)
SELECT t.type,
       COUNT(*) AS late_at_midpoint,
       SUM(CASE WHEN j.final_delay <= 15 THEN 1 ELSE 0 END) AS recovered,
       ROUND(100.0 * SUM(CASE WHEN j.final_delay <= 15 THEN 1 ELSE 0 END) / COUNT(*), 1) AS recovered_pct
FROM journeys j
JOIN trains t ON t.train_no = j.train_no
WHERE j.mid_delay >= 20
GROUP BY t.type
ORDER BY recovered_pct DESC;

-- Q8. Data check: does distance always increase along a route?
-- Concepts: LAG() with PARTITION BY, used to validate data. Expected: no rows.
WITH steps AS (
    SELECT train_no, seq, code, km,
           LAG(code) OVER (PARTITION BY train_no ORDER BY seq) AS prev_code,
           LAG(km)   OVER (PARTITION BY train_no ORDER BY seq) AS prev_km
    FROM stations
)
SELECT train_no, prev_code, prev_km, code, km
FROM steps
WHERE km <= prev_km
ORDER BY train_no, seq;
