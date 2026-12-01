-- 03_views.sql
-- Long-format storage, wide-format reading. The data stays normalized
-- while analysts get a familiar box score shape.

BEGIN;
SET search_path TO nba, public;

-- One row per (game, player) with each stat as its own column.
-- Conditional aggregation is the portable idiom; no crosstab extension
-- required.
CREATE OR REPLACE VIEW v_player_game_box AS
SELECT
    pgs.game_id,
    pgs.player_id,
    (p.first_name || ' ' || p.last_name)              AS player_name,
    MAX(CASE WHEN stat_code = 'MIN'  THEN stat_value END) AS min,
    MAX(CASE WHEN stat_code = 'PTS'  THEN stat_value END) AS pts,
    MAX(CASE WHEN stat_code = 'REB'  THEN stat_value END) AS reb,
    MAX(CASE WHEN stat_code = 'AST'  THEN stat_value END) AS ast,
    MAX(CASE WHEN stat_code = 'STL'  THEN stat_value END) AS stl,
    MAX(CASE WHEN stat_code = 'BLK'  THEN stat_value END) AS blk,
    MAX(CASE WHEN stat_code = 'TOV'  THEN stat_value END) AS tov,
    MAX(CASE WHEN stat_code = 'FGM'  THEN stat_value END) AS fgm,
    MAX(CASE WHEN stat_code = 'FGA'  THEN stat_value END) AS fga,
    MAX(CASE WHEN stat_code = 'FG3M' THEN stat_value END) AS fg3m,
    MAX(CASE WHEN stat_code = 'FG3A' THEN stat_value END) AS fg3a,
    MAX(CASE WHEN stat_code = 'FTM'  THEN stat_value END) AS ftm,
    MAX(CASE WHEN stat_code = 'FTA'  THEN stat_value END) AS fta
FROM player_game_stats pgs
JOIN players p USING (player_id)
GROUP BY pgs.game_id, pgs.player_id, p.first_name, p.last_name;

COMMENT ON VIEW v_player_game_box IS
  'Wide-format box score per game-player. Backed by long-format player_game_stats.';

-- A convenience view that joins teams and arenas onto games.
CREATE OR REPLACE VIEW v_games AS
SELECT
    g.game_id,
    g.game_date,
    g.is_playoff,
    hs.abbr || ' vs ' || as_.abbr          AS matchup,
    hs.name                                 AS home_team,
    hs.city                                 AS home_city,
    as_.name                                AS away_team,
    as_.city                                AS away_city,
    g.home_score,
    g.away_score,
    ar.name                                 AS arena,
    g.attendance
FROM games g
JOIN teams  hs  ON hs.team_id  = g.home_team_id
JOIN teams  as_ ON as_.team_id = g.away_team_id
JOIN arenas ar  ON ar.arena_id = g.arena_id;

-- A tiny helper function: per-team totals in a game.
-- Shows that stored logic lives inside the archive, not scattered
-- across clients.
CREATE OR REPLACE FUNCTION team_game_total(
    p_game_id TEXT,
    p_team_id SMALLINT,
    p_stat    TEXT
) RETURNS NUMERIC
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(SUM(pgs.stat_value), 0)
    FROM player_game_stats pgs
    JOIN player_team_seasons pts USING (player_id)
    JOIN games g ON g.game_id = pgs.game_id
    WHERE pgs.game_id    = p_game_id
      AND pgs.stat_code  = p_stat
      AND pts.team_id    = p_team_id
      AND pts.season_id  = g.season_id;
$$;

COMMIT;
