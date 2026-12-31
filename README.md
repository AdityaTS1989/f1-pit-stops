# F1 pit stops: who is really quicker?

I wanted to know which F1 teams get through the pits quicker when you compare
each stop with the other stops in the same race.

## What I found (2021 to 2026)

| Team | Average gap (s) | Rank | Median gap (s) | Rank |
|---|---|---|---|---|
| Red Bull | 0.416 | 1 | -0.326 | 1 |
| Mercedes | 0.429 | 2 | -0.195 | 3 |
| Ferrari | 0.468 | 3 | -0.204 | 2 |
| McLaren | 0.725 | 4 | -0.139 | 5 |

Gap = my stop minus the middle (median) stop of that race, so below 0 is quick.
The average gets pushed up by bad stops. The median is more like a normal day.

Red Bull is top on both, but I wouldn't call it a clear win. When I compare
Red Bull, Mercedes and Ferrari race by race, the differences in average gap are
too small to separate them. On the median, Red Bull's rough 95% range is clear
of Mercedes but overlaps a little with Ferrari.

## Red Bull season by season

Median gap in seconds. Lower is better.

```mermaid
xychart-beta
    title "Red Bull median gap to the race median"
    x-axis [2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025, 2026]
    y-axis "seconds" -0.7 --> 0.1
    line [-0.369, -0.333, -0.126, -0.526, -0.480, -0.594, -0.374, -0.611, -0.435, -0.376, -0.026, -0.259]
```

It stayed below 0 every year. 2025 was the weakest.

This chart uses the median. Red Bull's average gap was still above 0 in 9 of these 12 seasons, because a few slow stops pull the average up.

## Why Red Bull?

This started as a team competition at Imarticus Learning where each team argued
for one F1 franchise, and ours was Red Bull. Here I ask a smaller question that
the data can actually answer.

## Data

I use 5 tables: constructors, drivers, races, results and pit_stops.

They come from [TracingInsights RaceData](https://github.com/TracingInsights/RaceData),
which is built on jolpica-f1 data and shared under CC BY-NC-SA 4.0. I used
commit [`e3dc87c`](https://github.com/TracingInsights/RaceData/tree/e3dc87c4862e1cfeb2fbfec758233484defd3bc3),
with races up to 6 December 2026. The CSVs aren't copied into this repo.

## Running it

MySQL 8.0. Put the five CSVs from that commit's `data` folder in `C:/f1data/`,
enable local infile (`OPT_LOCAL_INFILE=1` on the Workbench connection), then run
the files in order. `00` drops and reloads the tables.

| File | What it does |
|---|---|
| `00_create_tables.sql` | Makes the tables and loads the CSVs |
| `01_data_checks.sql` | Checks the data, changes nothing |
| `02_cleaning_views.sql` | Cleaning rule and views |
| `03_team_ranking.sql` | Ranking, noise check and cutoff test |
| `04_red_bull_seasons.sql` | Red Bull year by year |

## How I did it

- Stops over 60 seconds are left out: 417 of 5,098 timed stops since 2021 (8.2%).
- Each stop is compared with the median of its own race, so a long pit lane
  doesn't hurt anyone.
- AlphaTauri is counted with RB, and Alfa Romeo with Sauber and Audi.
- Teams with under 20 stops aren't ranked.

I also reran it with 40 and 120 second limits. Red Bull stayed 1st on both
average and median. Ferrari and Mercedes swapped places on average.

## What this can't tell you

- The times are for the whole pit lane visit, not just the tyre change.
- Penalties served at a stop and queueing behind a team-mate can be included.
- The 60 second limit might drop some real crew mistakes.
- 9 stops in 2026 have no matching result row, so they're left out.
- The 95% ranges are rough. They treat races (or stops, for the median) as
  independent, which isn't quite true.

## Credits

- The competition was a team project. I wrote the first three of our first five
  queries and researched the case for Red Bull. Those queries aren't in this repo.
- I built this pit stop analysis with help from my team
