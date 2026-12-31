-- cleaning + views

USE f1_project;

-- share of stops over 60s
SELECT
    COUNT(*) AS timed_stops,
    SUM(CASE WHEN p.milliseconds > 60000 THEN 1 ELSE 0 END) AS removed_stops,
    ROUND(100 * AVG(CASE WHEN p.milliseconds > 60000 THEN 1 ELSE 0 END), 1)
        AS removed_pct
FROM pit_stops AS p
INNER JOIN races AS ra ON ra.raceId = p.raceId
WHERE ra.year >= 2021
  AND p.milliseconds IS NOT NULL;

-- all timed stops, renamed teams merged
CREATE OR REPLACE VIEW v_all_stops AS
SELECT
    p.raceId,
    ra.year,
    p.driverId,
    p.stop,
    CASE
        WHEN c.constructorRef IN ('alphatauri', 'rb') THEN 'AlphaTauri / RB'
        WHEN c.constructorRef IN ('alfa', 'sauber', 'audi')
            THEN 'Alfa Romeo / Sauber / Audi'
        ELSE c.name
    END AS team_name,
    c.constructorRef,
    p.milliseconds / 1000.0 AS stop_seconds
FROM pit_stops AS p
INNER JOIN races AS ra ON ra.raceId = p.raceId
INNER JOIN results AS r ON r.raceId = p.raceId AND r.driverId = p.driverId
INNER JOIN constructors AS c ON c.constructorId = r.constructorId
WHERE p.milliseconds IS NOT NULL;

-- 60s cutoff
CREATE OR REPLACE VIEW v_clean_stops AS
SELECT * FROM v_all_stops
WHERE stop_seconds <= 60;

-- gap to race median (no MEDIAN() in MySQL)
CREATE OR REPLACE VIEW v_stop_gap AS
WITH ranked AS (
    SELECT
        raceId,
        stop_seconds,
        ROW_NUMBER() OVER (PARTITION BY raceId ORDER BY stop_seconds) AS rn,
        COUNT(*)     OVER (PARTITION BY raceId)                       AS n
    FROM v_clean_stops
),
race_median AS (
    SELECT raceId, AVG(stop_seconds) AS median_seconds
    FROM ranked
    WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
    GROUP BY raceId
)
SELECT
    s.*,
    s.stop_seconds - m.median_seconds AS gap_seconds
FROM v_clean_stops AS s
INNER JOIN race_median AS m ON m.raceId = s.raceId;
