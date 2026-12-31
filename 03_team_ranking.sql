-- team ranking, 2021 onwards

USE f1_project;

-- negative = quicker. median_low/high ~95%
WITH ranked AS (
    SELECT
        team_name,
        gap_seconds,
        ROW_NUMBER() OVER (PARTITION BY team_name ORDER BY gap_seconds) AS rn,
        COUNT(*)     OVER (PARTITION BY team_name)                      AS n
    FROM v_stop_gap
    WHERE year >= 2021
),
team_stats AS (
    SELECT
        team_name,
        MAX(n)           AS total_stops,
        AVG(gap_seconds) AS avg_gap,
        AVG(CASE WHEN rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
                 THEN gap_seconds END) AS median_gap,
        MAX(CASE WHEN rn = GREATEST(1, FLOOR(n / 2 - 0.98 * SQRT(n)))
                 THEN gap_seconds END) AS median_low,
        MAX(CASE WHEN rn = LEAST(n, CEIL(n / 2 + 1 + 0.98 * SQRT(n)))
                 THEN gap_seconds END) AS median_high
    FROM ranked
    GROUP BY team_name
    HAVING MAX(n) >= 20
)
SELECT
    team_name,
    total_stops,
    ROUND(avg_gap, 3)                    AS avg_gap_seconds,
    RANK() OVER (ORDER BY avg_gap)       AS rank_by_average,
    ROUND(median_gap, 3)                 AS median_gap_seconds,
    RANK() OVER (ORDER BY median_gap)    AS rank_by_median,
    ROUND(median_low, 3)                 AS median_low,
    ROUND(median_high, 3)                AS median_high
FROM team_stats
ORDER BY avg_gap;

-- top 3 compared race by race, ~95% range
WITH team_race AS (
    SELECT team_name, raceId, AVG(gap_seconds) AS race_gap
    FROM v_stop_gap
    WHERE year >= 2021
      AND team_name IN ('Ferrari', 'Mercedes', 'Red Bull')
    GROUP BY team_name, raceId
),
pairs AS (
    SELECT
        a.team_name AS team_a,
        b.team_name AS team_b,
        COUNT(*)    AS races,
        AVG(a.race_gap - b.race_gap) AS diff,
        1.96 * STDDEV_SAMP(a.race_gap - b.race_gap) / SQRT(COUNT(*)) AS margin
    FROM team_race AS a
    INNER JOIN team_race AS b
        ON a.raceId = b.raceId AND a.team_name < b.team_name
    GROUP BY a.team_name, b.team_name
)
SELECT
    team_a,
    team_b,
    races,
    ROUND(diff, 3)          AS a_minus_b_seconds,
    ROUND(diff - margin, 3) AS range_low,
    ROUND(diff + margin, 3) AS range_high,
    CASE WHEN ABS(diff) > margin THEN 'real gap'
         ELSE 'too close to call' END AS verdict
FROM pairs;

-- same ranking at 40 / 60 / 120s
WITH limits AS (
    SELECT 40 AS limit_s UNION ALL SELECT 60 UNION ALL SELECT 120
),
kept AS (
    SELECT l.limit_s, s.raceId, s.year, s.team_name, s.stop_seconds
    FROM limits AS l
    INNER JOIN v_all_stops AS s ON s.stop_seconds <= l.limit_s
    WHERE s.year >= 2021
),
race_ranked AS (
    SELECT
        kept.*,
        ROW_NUMBER() OVER (PARTITION BY limit_s, raceId ORDER BY stop_seconds) AS rn,
        COUNT(*)     OVER (PARTITION BY limit_s, raceId) AS n
    FROM kept
),
race_median AS (
    SELECT limit_s, raceId, AVG(stop_seconds) AS median_seconds
    FROM race_ranked
    WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
    GROUP BY limit_s, raceId
),
gaps AS (
    SELECT k.limit_s, k.team_name, k.stop_seconds - m.median_seconds AS gap
    FROM kept AS k
    INNER JOIN race_median AS m
        ON m.limit_s = k.limit_s AND m.raceId = k.raceId
),
team_ranked AS (
    SELECT
        gaps.*,
        ROW_NUMBER() OVER (PARTITION BY limit_s, team_name ORDER BY gap) AS rn,
        COUNT(*)     OVER (PARTITION BY limit_s, team_name) AS n
    FROM gaps
),
team_stats AS (
    SELECT
        limit_s,
        team_name,
        AVG(gap) AS avg_gap,
        AVG(CASE WHEN rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
                 THEN gap END) AS median_gap
    FROM team_ranked
    GROUP BY limit_s, team_name
    HAVING MAX(n) >= 20
),
final AS (
    SELECT
        team_stats.*,
        RANK() OVER (PARTITION BY limit_s ORDER BY avg_gap)    AS rank_by_average,
        RANK() OVER (PARTITION BY limit_s ORDER BY median_gap) AS rank_by_median
    FROM team_stats
)
SELECT
    limit_s AS cutoff_seconds,
    team_name,
    ROUND(avg_gap, 3)    AS avg_gap_seconds,
    rank_by_average,
    ROUND(median_gap, 3) AS median_gap_seconds,
    rank_by_median
FROM final
WHERE team_name IN ('Ferrari', 'Mercedes', 'Red Bull')
ORDER BY limit_s, rank_by_average;
