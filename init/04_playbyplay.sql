-- 04_playbyplay.sql
-- A time-series inside the RDBMS. Play-by-play is irregular,
-- high-cardinality, and its payload differs by event type.
-- JSONB keeps it typed-at-the-boundary while still queryable.

BEGIN;
SET search_path TO nba, public;

CREATE TABLE game_events (
    event_id    BIGSERIAL PRIMARY KEY,
    game_id     TEXT      NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    period      SMALLINT  NOT NULL CHECK (period BETWEEN 1 AND 10),
    game_clock  INTERVAL  NOT NULL,
    event_type  TEXT      NOT NULL,
    payload     JSONB     NOT NULL
);

CREATE INDEX ON game_events (game_id, period, game_clock);
CREATE INDEX ON game_events USING GIN (payload jsonb_path_ops);

-- A representative slice of Game 5's fourth quarter.
-- Payload shape varies by event_type; the JSONB column absorbs it.
INSERT INTO game_events (game_id, period, game_clock, event_type, payload) VALUES
  ('FIN2023G5', 4, '00:10:52'::interval, 'shot_made',
   '{"player_id": 1, "shot_type": "jump", "distance_ft": 18, "pts": 2}'),
  ('FIN2023G5', 4, '00:10:31'::interval, 'rebound',
   '{"player_id": 9, "rebound_type": "defensive"}'),
  ('FIN2023G5', 4, '00:09:48'::interval, 'shot_missed',
   '{"player_id": 8, "shot_type": "3pt", "distance_ft": 25}'),
  ('FIN2023G5', 4, '00:09:26'::interval, 'assist',
   '{"passer_id": 2, "scorer_id": 3, "pts": 3}'),
  ('FIN2023G5', 4, '00:08:14'::interval, 'turnover',
   '{"player_id": 10, "turnover_type": "bad_pass", "stolen_by": 6}'),
  ('FIN2023G5', 4, '00:07:02'::interval, 'foul',
   '{"player_id": 9, "foul_type": "shooting", "against": 1}'),
  ('FIN2023G5', 4, '00:06:59'::interval, 'free_throw',
   '{"player_id": 1, "attempt": 1, "of": 2, "made": true}'),
  ('FIN2023G5', 4, '00:06:59'::interval, 'free_throw',
   '{"player_id": 1, "attempt": 2, "of": 2, "made": true}'),
  ('FIN2023G5', 4, '00:00:57'::interval, 'timeout',
   '{"team_id": 13, "timeout_type": "full"}');

-- JSONB payload makes shot-chart-style queries cheap:
-- "all made shots in game 5 from 15+ feet, with distance."
CREATE OR REPLACE VIEW v_long_shots AS
SELECT
    game_id,
    period,
    game_clock,
    (payload->>'player_id')::INT         AS player_id,
    (payload->>'distance_ft')::NUMERIC   AS distance_ft,
    payload->>'shot_type'                AS shot_type
FROM game_events
WHERE event_type = 'shot_made'
  AND (payload->>'distance_ft')::NUMERIC >= 15;

COMMIT;
