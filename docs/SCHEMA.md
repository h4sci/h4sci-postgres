# 3NF NBA Schema — Design Notes

A compact Postgres schema modeled on public NBA data
(teams, arenas, players, games, box scores, play-by-play).
Sources: basketball-reference.com and the NBA Advanced Stats pages.
Normalized to third normal form: every non-key column depends on
the key, the whole key, and nothing but the key.

## Entities

```
conferences(conference_id PK, name)
  └── divisions(division_id PK, name, conference_id FK)
         └── teams(team_id PK, abbr, name, city, state, division_id FK, founded_year)

arenas(arena_id PK, name, city, state, capacity, opened_year)

players(player_id PK, first_name, last_name, birth_date,
        height_cm, weight_kg, country)

seasons(season_id PK, start_year)  -- season_id = end_year, e.g. 2023 = '2022–23'

team_seasons(team_id, season_id, home_arena_id FK, head_coach)
  PK (team_id, season_id)

player_team_seasons(player_id, team_id, season_id,
                    jersey_number, primary_position)
  PK (player_id, team_id, season_id)

games(game_id PK, season_id FK, game_date, is_playoff,
      home_team_id FK, away_team_id FK, arena_id FK,
      home_score, away_score, attendance)
```

## Long-format box scores

Stored one row per (game, player, stat). Lets us add new stats
without altering the schema and lets us project to wide via a view.

```
stat_codes(stat_code PK, display_name, description)
   -- MIN, PTS, REB, AST, STL, BLK, TOV, FGM, FGA, FG3M, FG3A, FTM, FTA, PF

player_game_stats(game_id FK, player_id FK, stat_code FK, stat_value NUMERIC)
  PK (game_id, player_id, stat_code)
```

Wide view: `v_player_game_box` — one row per (game, player)
with each stat as its own column, built with conditional aggregation.

## Timeseries inside the RDBMS

Play-by-play is irregular, high-cardinality, and schema-flexible.
JSONB payload keeps it typed-at-the-boundary but queryable with
GIN indexes.

```
game_events(event_id PK, game_id FK, period, game_clock,
            event_type, payload JSONB)
```

## Why 3NF here?

- `city` sits on `teams` (depends on the team), not on `games`.
  A team's city is not a fact of a given game.
- `head_coach` sits on `team_seasons` (depends on team + season),
  not on `games`. One game between two teams doesn't own a coach.
- `jersey_number` sits on `player_team_seasons`, not on `players`.
  A player can change number between stints.
- `conference_id` sits on `divisions`, not duplicated on `teams`.

## Real data covered by the seed

- All 30 current NBA franchises with real abbreviations and arenas.
- 2022–23 season.
- Denver Nuggets vs Miami Heat — 2023 NBA Finals, games 1–5
  (June 1, 4, 7, 9, 12 2023) with actual final scores.
- Box scores for key players from Game 5 (clincher).
- Partial play-by-play for one game stored as JSONB.
