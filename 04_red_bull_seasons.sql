-- Red Bull by season

USE f1_project;

-- compare gaps, not raw seconds (calendar changes)
WITH ranked AS (
    SELECT
        year,
        stop_seconds,
        gap_seconds,
        ROW_NUMBER() OVER (PARTITION BY year ORDER BY gap_seconds) AS rn,
        COUNT(*)     OVER (PARTITION BY year)                      AS n
    FROM v_stop_gap
    WHERE constructorRef = 'red_bull'
      AND year >= 2015
)
SELECT
    year                        AS season,
    MAX(n)                      AS total_stops,
    ROUND(AVG(stop_seconds), 3) AS avg_seconds,
    ROUND(AVG(gap_seconds), 3)  AS avg_gap_seconds,
    ROUND(AVG(CASE WHEN rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
                   THEN gap_seconds END), 3) AS median_gap_seconds
FROM ranked
GROUP BY year
HAVING MAX(n) >= 15
ORDER BY year;
