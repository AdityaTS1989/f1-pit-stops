-- data checks

USE f1_project;

-- row counts
SELECT 'constructors' AS table_name, COUNT(*) AS total_rows FROM constructors
UNION ALL SELECT 'drivers',   COUNT(*) FROM drivers
UNION ALL SELECT 'races',     COUNT(*) FROM races
UNION ALL SELECT 'results',   COUNT(*) FROM results
UNION ALL SELECT 'pit_stops', COUNT(*) FROM pit_stops;

-- nulls
SELECT
    COUNT(*)                       AS total_rows,
    COUNT(*) - COUNT(`time`)       AS missing_time,
    COUNT(*) - COUNT(duration)     AS missing_duration,
    COUNT(*) - COUNT(milliseconds) AS missing_milliseconds
FROM pit_stops;

-- duplicates
SELECT raceId, driverId, stop, COUNT(*) AS copies
FROM pit_stops
GROUP BY raceId, driverId, stop
HAVING COUNT(*) > 1;

SELECT r.raceId, r.driverId, COUNT(*) AS copies
FROM results AS r
INNER JOIN races AS ra ON ra.raceId = r.raceId
WHERE ra.year >= 2015
GROUP BY r.raceId, r.driverId
HAVING COUNT(*) > 1;

-- stops with no result row
SELECT
    ra.year,
    ra.name AS grand_prix,
    CONCAT(d.forename, ' ', d.surname) AS driver,
    COUNT(*) AS unmatched_stops,
    (SELECT COUNT(*) FROM results AS x WHERE x.raceId = p.raceId)
        AS results_rows_in_race
FROM pit_stops AS p
INNER JOIN races AS ra ON ra.raceId = p.raceId
INNER JOIN drivers AS d ON d.driverId = p.driverId
LEFT JOIN results AS r ON r.raceId = p.raceId AND r.driverId = p.driverId
WHERE r.resultId IS NULL
GROUP BY p.raceId, p.driverId, ra.year, ra.name, d.forename, d.surname
ORDER BY ra.year, ra.name, driver;
-- Fittipaldi: 9 stops in 4 late-2026 races with no result row, looks like a bad driver id

-- stops over 60s
SELECT
    ra.year,
    ra.name AS grand_prix,
    COUNT(*)                             AS stops_over_60s,
    ROUND(MIN(p.milliseconds) / 1000, 1) AS shortest_seconds,
    ROUND(MAX(p.milliseconds) / 1000, 1) AS longest_seconds
FROM pit_stops AS p
INNER JOIN races AS ra ON ra.raceId = p.raceId
WHERE p.milliseconds > 60000
GROUP BY ra.raceId, ra.year, ra.name
ORDER BY longest_seconds DESC;
-- mostly stoppages

-- races without results
SELECT ra.year, COUNT(*) AS races_without_results
FROM races AS ra
LEFT JOIN results AS r ON r.raceId = ra.raceId
WHERE r.resultId IS NULL
GROUP BY ra.year
ORDER BY ra.year;

-- team codes since 2021
SELECT c.constructorRef, c.name,
       MIN(ra.year) AS first_year, MAX(ra.year) AS last_year,
       COUNT(*) AS total_stops
FROM pit_stops AS p
INNER JOIN races AS ra ON ra.raceId = p.raceId
INNER JOIN results AS r ON r.raceId = p.raceId AND r.driverId = p.driverId
INNER JOIN constructors AS c ON c.constructorId = r.constructorId
WHERE ra.year >= 2021
GROUP BY c.constructorId, c.constructorRef, c.name
ORDER BY c.name;
