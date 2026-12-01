#!/usr/bin/env bash
# Open DuckDB and attach the running Postgres as a schema.
# After attach, we `USE pg.nba` so bare table names (teams, games, ...)
# resolve directly — tab completion then lists the NBA tables without
# having to type the `pg.nba.` prefix.
#
# Requires: duckdb >= 0.9 (postgres extension bundled since 0.10).
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
  # shellcheck disable=SC1091
  set -a; source .env; set +a
fi

USER="${POSTGRES_USER:-h4sci}"
PASS="${POSTGRES_PASSWORD:-changeme}"
DB="${POSTGRES_DB:-nba}"
PORT="${POSTGRES_PORT:-5432}"

cat <<'EOF'
Attached Postgres as `pg`, switched schema to `nba`.
Bare table names now resolve — tab completion will show them.

── Basics ─────────────────────────────────────────────
  SHOW TABLES;
  DESCRIBE teams;
  SELECT abbr, name FROM teams ORDER BY abbr LIMIT 5;
  SELECT player_name, pts, reb, ast
    FROM v_player_game_box
    WHERE game_id = 'FIN2023G5'
    ORDER BY pts DESC NULLS LAST;

── Things DuckDB does that psql does not ──────────────

  -- 1. SUMMARIZE — one line, full column profile
  --    (min/max/unique/mean/stddev/quartiles/nulls).
  SUMMARIZE player_game_stats;

  -- 1a. SUMMARIZE a filtered projection. Here: profile
  --     the distribution of ASSISTS across every row.
  SUMMARIZE (SELECT stat_value AS assists
             FROM player_game_stats
             WHERE stat_code = 'AST');

  -- 2. First-class PIVOT — the long → wide reshape as one
  --    statement, no conditional aggregation. Same result
  --    as v_player_game_box but you can slice on the fly.
  PIVOT (SELECT * FROM player_game_stats
         WHERE game_id = 'FIN2023G5')
    ON stat_code
    USING SUM(stat_value)
    GROUP BY player_id
    ORDER BY PTS DESC NULLS LAST;

  -- 2a. PIVOT + two JOINs — wrap the PIVOT as a subquery and
  --     attach player names AND team abbreviation. The team lives
  --     on player_team_seasons (a player can change teams), so
  --     filter that join to the 2022-23 season.
  --     Dropping the game_id filter gives series totals.
  SELECT p.first_name || ' ' || p.last_name AS player,
         t.abbr AS team,
         b.PTS, b.REB, b.AST, b.FG3M
    FROM (PIVOT (SELECT * FROM player_game_stats)
            ON stat_code
            USING SUM(stat_value)
            GROUP BY player_id) b
    JOIN players p USING (player_id)
    JOIN player_team_seasons pts
      ON pts.player_id = b.player_id
     AND pts.season_id = 2023
    JOIN teams t USING (team_id)
    ORDER BY b.PTS DESC NULLS LAST
    LIMIT 10;

  -- 3. Export a Postgres query to Parquet for sharing or
  --    long-term archiving. One command, columnar + compressed.
  COPY (SELECT * FROM v_player_game_box) TO 'box_scores.parquet'
    (FORMAT PARQUET);

  -- 4. Cross-source join — mix Postgres with a local file.
  --    (DuckDB reads the CSV; the join runs in DuckDB.)
  --    SELECT t.name, c.wins
  --      FROM teams t
  --      JOIN 'standings.csv' c USING (abbr);

── Leave with .quit ───────────────────────────────────
EOF

exec duckdb -cmd "INSTALL postgres;" \
            -cmd "LOAD postgres;" \
            -cmd "ATTACH 'host=localhost port=${PORT} user=${USER} password=${PASS} dbname=${DB}' AS pg (TYPE POSTGRES, READ_ONLY);" \
            -cmd "USE pg.nba;"
