-- 05_roles.sql
-- Granular access management: roles and row-level security.
-- The database, not the client app, decides who sees what.

BEGIN;
SET search_path TO nba, public;

-- ---------------------------------------------------------------
-- Role hierarchy
-- ---------------------------------------------------------------
--   nba_reader   -- read-only across everything (the default analyst)
--   nba_coach    -- can see & edit stats for their own team only
--   nba_admin    -- full access (migrations, seeds)
--
-- The POSTGRES_USER from the compose file ends up with superuser;
-- use these roles for everything else.
-- ---------------------------------------------------------------

CREATE ROLE nba_reader NOLOGIN;
CREATE ROLE nba_coach  NOLOGIN;
CREATE ROLE nba_admin  NOLOGIN;

GRANT USAGE ON SCHEMA nba TO nba_reader, nba_coach, nba_admin;

GRANT SELECT ON ALL TABLES    IN SCHEMA nba TO nba_reader;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA nba TO nba_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA nba
  GRANT SELECT ON TABLES TO nba_reader;

GRANT ALL ON ALL TABLES    IN SCHEMA nba TO nba_admin;
GRANT ALL ON ALL SEQUENCES IN SCHEMA nba TO nba_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA nba
  GRANT ALL ON TABLES TO nba_admin;

-- A coach can read everything but only write stats for their team.
GRANT SELECT ON ALL TABLES IN SCHEMA nba TO nba_coach;
GRANT INSERT, UPDATE, DELETE ON player_game_stats TO nba_coach;

-- ---------------------------------------------------------------
-- Row-level security: a coach only sees stats for their own team.
-- We identify the team through a per-session setting:
--     SET app.team_id = '16';   -- Denver
-- ---------------------------------------------------------------
ALTER TABLE player_game_stats ENABLE ROW LEVEL SECURITY;

CREATE POLICY coach_sees_own_team ON player_game_stats
  FOR ALL
  TO nba_coach
  USING (
    EXISTS (
      SELECT 1
      FROM player_team_seasons pts
      JOIN games g ON g.game_id = player_game_stats.game_id
      WHERE pts.player_id = player_game_stats.player_id
        AND pts.season_id = g.season_id
        AND pts.team_id   = current_setting('app.team_id', TRUE)::SMALLINT
    )
  );

-- Readers and admins bypass the policy (they already have the
-- privileges they need).
CREATE POLICY reader_sees_all ON player_game_stats
  FOR SELECT
  TO nba_reader, nba_admin
  USING (TRUE);

COMMIT;
