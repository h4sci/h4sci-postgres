-- 01_schema.sql
-- 3NF NBA schema. Every non-key column depends on the key,
-- the whole key, and nothing but the key. See docs/SCHEMA.md.

BEGIN;

CREATE SCHEMA IF NOT EXISTS nba;
SET search_path TO nba, public;

-- ---------------------------------------------------------------
-- Conferences / divisions / teams
-- ---------------------------------------------------------------
CREATE TABLE conferences (
    conference_id SMALLSERIAL PRIMARY KEY,
    name          TEXT NOT NULL UNIQUE
);

CREATE TABLE divisions (
    division_id   SMALLSERIAL PRIMARY KEY,
    name          TEXT NOT NULL,
    conference_id SMALLINT NOT NULL REFERENCES conferences(conference_id),
    UNIQUE (conference_id, name)
);

CREATE TABLE teams (
    team_id      SMALLSERIAL PRIMARY KEY,
    abbr         CHAR(3)    NOT NULL UNIQUE,
    name         TEXT       NOT NULL,
    city         TEXT       NOT NULL,
    state        CHAR(2),
    division_id  SMALLINT   NOT NULL REFERENCES divisions(division_id),
    founded_year SMALLINT   NOT NULL CHECK (founded_year BETWEEN 1946 AND 2100)
);

-- ---------------------------------------------------------------
-- Arenas live independently: an arena can host many teams over time
-- (and sometimes neutral-site games).
-- ---------------------------------------------------------------
CREATE TABLE arenas (
    arena_id    SERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    city        TEXT NOT NULL,
    state       CHAR(2),
    capacity    INTEGER CHECK (capacity > 0),
    opened_year SMALLINT
);

-- ---------------------------------------------------------------
-- Players — identity only. Jersey number and position belong to
-- the player-team-season tuple, not to the player.
-- ---------------------------------------------------------------
CREATE TABLE players (
    player_id   SERIAL PRIMARY KEY,
    first_name  TEXT NOT NULL,
    last_name   TEXT NOT NULL,
    birth_date  DATE,
    height_cm   SMALLINT CHECK (height_cm BETWEEN 140 AND 240),
    weight_kg   SMALLINT CHECK (weight_kg BETWEEN 50 AND 200),
    country     TEXT
);

CREATE INDEX ON players (last_name, first_name);

-- ---------------------------------------------------------------
-- Seasons. season_id = end year (2023 means the 2022-23 season).
-- ---------------------------------------------------------------
CREATE TABLE seasons (
    season_id  SMALLINT PRIMARY KEY CHECK (season_id BETWEEN 1947 AND 2100),
    start_year SMALLINT NOT NULL GENERATED ALWAYS AS (season_id - 1) STORED
);

-- ---------------------------------------------------------------
-- team_seasons: a team's coach and home arena belong to the
-- (team, season) pair. They change over time.
-- ---------------------------------------------------------------
CREATE TABLE team_seasons (
    team_id       SMALLINT NOT NULL REFERENCES teams(team_id),
    season_id     SMALLINT NOT NULL REFERENCES seasons(season_id),
    home_arena_id INTEGER  NOT NULL REFERENCES arenas(arena_id),
    head_coach    TEXT     NOT NULL,
    PRIMARY KEY (team_id, season_id)
);

-- ---------------------------------------------------------------
-- player_team_seasons: a player's jersey and position for a stint
-- with a team in a given season. A player can appear on multiple
-- teams in a season (trades) and change number between stints.
-- ---------------------------------------------------------------
CREATE TABLE player_team_seasons (
    player_id        INTEGER  NOT NULL REFERENCES players(player_id),
    team_id          SMALLINT NOT NULL REFERENCES teams(team_id),
    season_id        SMALLINT NOT NULL REFERENCES seasons(season_id),
    jersey_number    SMALLINT CHECK (jersey_number BETWEEN 0 AND 99),
    primary_position TEXT CHECK (primary_position IN ('PG','SG','SF','PF','C')),
    PRIMARY KEY (player_id, team_id, season_id)
);

-- ---------------------------------------------------------------
-- Games. arena_id is explicit (handles neutral-site games cleanly).
-- ---------------------------------------------------------------
CREATE TABLE games (
    game_id      TEXT     PRIMARY KEY,                       -- e.g. 'FIN2023G5'
    season_id    SMALLINT NOT NULL REFERENCES seasons(season_id),
    game_date    DATE     NOT NULL,
    is_playoff   BOOLEAN  NOT NULL DEFAULT FALSE,
    home_team_id SMALLINT NOT NULL REFERENCES teams(team_id),
    away_team_id SMALLINT NOT NULL REFERENCES teams(team_id),
    arena_id     INTEGER  NOT NULL REFERENCES arenas(arena_id),
    home_score   SMALLINT CHECK (home_score >= 0),
    away_score   SMALLINT CHECK (away_score >= 0),
    attendance   INTEGER,
    CHECK (home_team_id <> away_team_id)
);

CREATE INDEX ON games (game_date);
CREATE INDEX ON games (season_id);

-- ---------------------------------------------------------------
-- Long-format box scores: one row per (game, player, stat).
-- Adding a new stat (e.g. defensive load) = one INSERT into
-- stat_codes, no schema migration.
-- ---------------------------------------------------------------
CREATE TABLE stat_codes (
    stat_code    TEXT PRIMARY KEY,
    display_name TEXT NOT NULL,
    description  TEXT
);

CREATE TABLE player_game_stats (
    game_id    TEXT    NOT NULL REFERENCES games(game_id) ON DELETE CASCADE,
    player_id  INTEGER NOT NULL REFERENCES players(player_id),
    stat_code  TEXT    NOT NULL REFERENCES stat_codes(stat_code),
    stat_value NUMERIC NOT NULL,
    PRIMARY KEY (game_id, player_id, stat_code)
);

CREATE INDEX ON player_game_stats (player_id, stat_code);

COMMIT;
