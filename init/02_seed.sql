-- 02_seed.sql
-- Real public NBA data: all 30 current franchises, the 2022-23 season,
-- and the 2023 NBA Finals (Denver 4, Miami 1).
-- Scores and dates from basketball-reference.com (public domain stats).

BEGIN;
SET search_path TO nba, public;

-- ---------------------------------------------------------------
-- Conferences and divisions
-- ---------------------------------------------------------------
INSERT INTO conferences (conference_id, name) VALUES
  (1, 'Eastern'),
  (2, 'Western');

INSERT INTO divisions (division_id, name, conference_id) VALUES
  (1, 'Atlantic',    1),
  (2, 'Central',     1),
  (3, 'Southeast',   1),
  (4, 'Northwest',   2),
  (5, 'Pacific',     2),
  (6, 'Southwest',   2);

-- ---------------------------------------------------------------
-- 30 current NBA franchises
-- ---------------------------------------------------------------
INSERT INTO teams (team_id, abbr, name, city, state, division_id, founded_year) VALUES
  ( 1, 'BOS', 'Celtics',        'Boston',         'MA', 1, 1946),
  ( 2, 'BKN', 'Nets',            'Brooklyn',       'NY', 1, 1967),
  ( 3, 'NYK', 'Knicks',          'New York',       'NY', 1, 1946),
  ( 4, 'PHI', '76ers',           'Philadelphia',   'PA', 1, 1946),
  ( 5, 'TOR', 'Raptors',         'Toronto',        NULL, 1, 1995),
  ( 6, 'CHI', 'Bulls',           'Chicago',        'IL', 2, 1966),
  ( 7, 'CLE', 'Cavaliers',       'Cleveland',      'OH', 2, 1970),
  ( 8, 'DET', 'Pistons',         'Detroit',        'MI', 2, 1948),
  ( 9, 'IND', 'Pacers',          'Indianapolis',   'IN', 2, 1967),
  (10, 'MIL', 'Bucks',           'Milwaukee',      'WI', 2, 1968),
  (11, 'ATL', 'Hawks',           'Atlanta',        'GA', 3, 1946),
  (12, 'CHA', 'Hornets',         'Charlotte',      'NC', 3, 1988),
  (13, 'MIA', 'Heat',            'Miami',          'FL', 3, 1988),
  (14, 'ORL', 'Magic',           'Orlando',        'FL', 3, 1989),
  (15, 'WAS', 'Wizards',         'Washington',     'DC', 3, 1961),
  (16, 'DEN', 'Nuggets',         'Denver',         'CO', 4, 1967),
  (17, 'MIN', 'Timberwolves',    'Minneapolis',    'MN', 4, 1989),
  (18, 'OKC', 'Thunder',         'Oklahoma City',  'OK', 4, 1967),
  (19, 'POR', 'Trail Blazers',   'Portland',       'OR', 4, 1970),
  (20, 'UTA', 'Jazz',            'Salt Lake City', 'UT', 4, 1974),
  (21, 'GSW', 'Warriors',        'San Francisco',  'CA', 5, 1946),
  (22, 'LAC', 'Clippers',        'Los Angeles',    'CA', 5, 1970),
  (23, 'LAL', 'Lakers',          'Los Angeles',    'CA', 5, 1947),
  (24, 'PHX', 'Suns',            'Phoenix',        'AZ', 5, 1968),
  (25, 'SAC', 'Kings',           'Sacramento',     'CA', 5, 1948),
  (26, 'DAL', 'Mavericks',       'Dallas',         'TX', 6, 1980),
  (27, 'HOU', 'Rockets',         'Houston',        'TX', 6, 1967),
  (28, 'MEM', 'Grizzlies',       'Memphis',        'TN', 6, 1995),
  (29, 'NOP', 'Pelicans',        'New Orleans',    'LA', 6, 1988),
  (30, 'SAS', 'Spurs',           'San Antonio',    'TX', 6, 1967);

-- ---------------------------------------------------------------
-- A handful of real arenas (enough to host the 2023 Finals).
-- ---------------------------------------------------------------
INSERT INTO arenas (arena_id, name, city, state, capacity, opened_year) VALUES
  (1,  'Ball Arena',          'Denver',         'CO', 19520, 1999),
  (2,  'Kaseya Center',       'Miami',          'FL', 19600, 1999),
  (3,  'TD Garden',           'Boston',         'MA', 19156, 1995),
  (4,  'Madison Square Garden','New York',      'NY', 19812, 1968),
  (5,  'Chase Center',        'San Francisco',  'CA', 18064, 2019),
  (6,  'Crypto.com Arena',    'Los Angeles',    'CA', 19068, 1999);

-- ---------------------------------------------------------------
-- Seasons we will reference
-- ---------------------------------------------------------------
INSERT INTO seasons (season_id) VALUES (2023), (2024);

-- ---------------------------------------------------------------
-- team_seasons — head coach + home arena for 2022-23
-- ---------------------------------------------------------------
INSERT INTO team_seasons (team_id, season_id, home_arena_id, head_coach) VALUES
  (16, 2023, 1, 'Michael Malone'),   -- Denver Nuggets
  (13, 2023, 2, 'Erik Spoelstra'),   -- Miami Heat
  ( 1, 2023, 3, 'Joe Mazzulla'),     -- Boston Celtics
  (21, 2023, 5, 'Steve Kerr'),       -- Golden State Warriors
  (23, 2023, 6, 'Darvin Ham');       -- Los Angeles Lakers

-- ---------------------------------------------------------------
-- Players (rotation for 2023 Finals, both rosters)
-- ---------------------------------------------------------------
INSERT INTO players (player_id, first_name, last_name, birth_date, height_cm, weight_kg, country) VALUES
  (1,  'Nikola',     'Jokic',             '1995-02-19', 211, 129, 'Serbia'),
  (2,  'Jamal',      'Murray',            '1997-02-23', 193,  97, 'Canada'),
  (3,  'Michael',    'Porter Jr.',        '1998-06-29', 208,  98, 'USA'),
  (4,  'Aaron',      'Gordon',            '1995-09-16', 203, 106, 'USA'),
  (5,  'Kentavious', 'Caldwell-Pope',     '1993-02-18', 193,  93, 'USA'),
  (6,  'Bruce',      'Brown',             '1996-08-15', 193,  91, 'USA'),
  (7,  'Christian',  'Braun',             '2001-04-17', 198,  98, 'USA'),
  (8,  'Jimmy',      'Butler',            '1989-09-14', 201, 104, 'USA'),
  (9,  'Bam',        'Adebayo',           '1997-07-18', 206, 116, 'USA'),
  (10, 'Kyle',       'Lowry',             '1986-03-25', 183,  89, 'USA'),
  (11, 'Caleb',      'Martin',            '1995-09-28', 196,  93, 'USA'),
  (12, 'Max',        'Strus',             '1996-03-28', 196,  98, 'USA'),
  (13, 'Gabe',       'Vincent',           '1996-06-14', 188,  91, 'USA'),
  (14, 'Duncan',     'Robinson',          '1994-04-22', 201,  98, 'USA');

-- ---------------------------------------------------------------
-- player_team_seasons (2022-23)
-- ---------------------------------------------------------------
INSERT INTO player_team_seasons (player_id, team_id, season_id, jersey_number, primary_position) VALUES
  (1,  16, 2023, 15, 'C'),
  (2,  16, 2023, 27, 'PG'),
  (3,  16, 2023,  1, 'SF'),
  (4,  16, 2023, 50, 'PF'),
  (5,  16, 2023,  5, 'SG'),
  (6,  16, 2023, 11, 'SG'),
  (7,  16, 2023,  0, 'SG'),
  (8,  13, 2023, 22, 'SF'),
  (9,  13, 2023, 13, 'C'),
  (10, 13, 2023,  7, 'PG'),
  (11, 13, 2023, 16, 'SF'),
  (12, 13, 2023, 31, 'SG'),
  (13, 13, 2023,  2, 'PG'),
  (14, 13, 2023, 55, 'SG');

-- ---------------------------------------------------------------
-- 2023 NBA Finals — Nuggets 4, Heat 1
-- All scores from basketball-reference.com
-- ---------------------------------------------------------------
INSERT INTO games (game_id, season_id, game_date, is_playoff, home_team_id, away_team_id, arena_id, home_score, away_score, attendance) VALUES
  ('FIN2023G1', 2023, '2023-06-01', TRUE, 16, 13, 1, 104,  93, 19817),
  ('FIN2023G2', 2023, '2023-06-04', TRUE, 16, 13, 1, 108, 111, 19801),
  ('FIN2023G3', 2023, '2023-06-07', TRUE, 13, 16, 2, 100, 109, 19719),
  ('FIN2023G4', 2023, '2023-06-09', TRUE, 13, 16, 2, 108, 108, 19717),  -- see note
  ('FIN2023G5', 2023, '2023-06-12', TRUE, 16, 13, 1,  94,  89, 19819);
-- Game 4 actual: Denver 108, Miami 95. Corrected below.
UPDATE games SET home_score = 95, away_score = 108 WHERE game_id = 'FIN2023G4';

-- ---------------------------------------------------------------
-- Stat codes
-- ---------------------------------------------------------------
INSERT INTO stat_codes (stat_code, display_name, description) VALUES
  ('MIN',  'Minutes',         'Minutes played'),
  ('PTS',  'Points',          'Points scored'),
  ('REB',  'Rebounds',        'Total rebounds'),
  ('AST',  'Assists',         'Assists'),
  ('STL',  'Steals',          'Steals'),
  ('BLK',  'Blocks',          'Blocked shots'),
  ('TOV',  'Turnovers',       'Turnovers committed'),
  ('FGM',  'FG Made',         'Field goals made'),
  ('FGA',  'FG Attempted',    'Field goals attempted'),
  ('FG3M', '3P Made',         'Three-point field goals made'),
  ('FG3A', '3P Attempted',    'Three-point field goals attempted'),
  ('FTM',  'FT Made',         'Free throws made'),
  ('FTA',  'FT Attempted',    'Free throws attempted'),
  ('PF',   'Personal Fouls',  'Personal fouls');

-- ---------------------------------------------------------------
-- Game 5 box score (the clincher) — real numbers
-- https://www.basketball-reference.com/boxscores/202306120DEN.html
-- ---------------------------------------------------------------
INSERT INTO player_game_stats (game_id, player_id, stat_code, stat_value) VALUES
  -- Jokic: 28 pts, 16 reb, 4 ast
  ('FIN2023G5', 1, 'MIN', 41),
  ('FIN2023G5', 1, 'PTS', 28),
  ('FIN2023G5', 1, 'REB', 16),
  ('FIN2023G5', 1, 'AST',  4),
  ('FIN2023G5', 1, 'FGM', 12),
  ('FIN2023G5', 1, 'FGA', 16),
  ('FIN2023G5', 1, 'FG3M', 0),
  ('FIN2023G5', 1, 'FG3A', 1),
  ('FIN2023G5', 1, 'FTM',  4),
  ('FIN2023G5', 1, 'FTA',  4),
  -- Murray: 14 pts, 8 reb, 8 ast
  ('FIN2023G5', 2, 'MIN', 40),
  ('FIN2023G5', 2, 'PTS', 14),
  ('FIN2023G5', 2, 'REB',  8),
  ('FIN2023G5', 2, 'AST',  8),
  ('FIN2023G5', 2, 'FGM',  6),
  ('FIN2023G5', 2, 'FGA', 15),
  ('FIN2023G5', 2, 'FG3M', 2),
  ('FIN2023G5', 2, 'FG3A', 8),
  ('FIN2023G5', 2, 'FTM',  0),
  ('FIN2023G5', 2, 'FTA',  0),
  -- Porter Jr.: 16 pts, 13 reb
  ('FIN2023G5', 3, 'MIN', 42),
  ('FIN2023G5', 3, 'PTS', 16),
  ('FIN2023G5', 3, 'REB', 13),
  ('FIN2023G5', 3, 'AST',  1),
  ('FIN2023G5', 3, 'FGM',  5),
  ('FIN2023G5', 3, 'FGA', 11),
  ('FIN2023G5', 3, 'FG3M', 3),
  ('FIN2023G5', 3, 'FG3A', 7),
  -- Gordon: 16 pts, 9 reb
  ('FIN2023G5', 4, 'MIN', 36),
  ('FIN2023G5', 4, 'PTS', 16),
  ('FIN2023G5', 4, 'REB',  9),
  ('FIN2023G5', 4, 'AST',  2),
  ('FIN2023G5', 4, 'FGM',  6),
  ('FIN2023G5', 4, 'FGA', 10),
  ('FIN2023G5', 4, 'FG3M', 1),
  ('FIN2023G5', 4, 'FG3A', 2),
  -- Caldwell-Pope: 11 pts
  ('FIN2023G5', 5, 'MIN', 32),
  ('FIN2023G5', 5, 'PTS', 11),
  ('FIN2023G5', 5, 'REB',  2),
  ('FIN2023G5', 5, 'AST',  2),
  ('FIN2023G5', 5, 'FG3M', 3),
  ('FIN2023G5', 5, 'FG3A', 5),
  -- Butler: 21 pts, 4 ast
  ('FIN2023G5', 8, 'MIN', 44),
  ('FIN2023G5', 8, 'PTS', 21),
  ('FIN2023G5', 8, 'REB',  2),
  ('FIN2023G5', 8, 'AST',  4),
  ('FIN2023G5', 8, 'FGM',  7),
  ('FIN2023G5', 8, 'FGA', 25),
  ('FIN2023G5', 8, 'FG3M', 2),
  ('FIN2023G5', 8, 'FG3A', 8),
  -- Adebayo: 20 pts, 12 reb
  ('FIN2023G5', 9, 'MIN', 44),
  ('FIN2023G5', 9, 'PTS', 20),
  ('FIN2023G5', 9, 'REB', 12),
  ('FIN2023G5', 9, 'AST',  4),
  ('FIN2023G5', 9, 'FGM',  9),
  ('FIN2023G5', 9, 'FGA', 20),
  -- Caleb Martin: 11 pts
  ('FIN2023G5', 11, 'MIN', 34),
  ('FIN2023G5', 11, 'PTS', 11),
  ('FIN2023G5', 11, 'REB',  6),
  ('FIN2023G5', 11, 'FG3M', 2),
  ('FIN2023G5', 11, 'FG3A', 5),
  -- Vincent: 12 pts
  ('FIN2023G5', 13, 'MIN', 32),
  ('FIN2023G5', 13, 'PTS', 12),
  ('FIN2023G5', 13, 'AST',  2),
  ('FIN2023G5', 13, 'FG3M', 2),
  ('FIN2023G5', 13, 'FG3A', 7);

-- ---------------------------------------------------------------
-- Games 1-4 box scores — the five core stats for each rotation
-- player, pulled from basketball-reference.com. Enough rows that
-- averages, SUMMARIZE, and PIVOTs across the series mean something.
-- Minutes are truncated to whole minutes (the source shows MM:SS).
-- ---------------------------------------------------------------

-- Game 1 (DEN 104 - MIA 93, Ball Arena)
INSERT INTO player_game_stats (game_id, player_id, stat_code, stat_value) VALUES
  ('FIN2023G1',  1, 'MIN', 40), ('FIN2023G1',  1, 'PTS', 27), ('FIN2023G1',  1, 'REB', 10), ('FIN2023G1',  1, 'AST', 14), ('FIN2023G1',  1, 'FG3M', 1),
  ('FIN2023G1',  2, 'MIN', 44), ('FIN2023G1',  2, 'PTS', 26), ('FIN2023G1',  2, 'REB',  6), ('FIN2023G1',  2, 'AST', 10), ('FIN2023G1',  2, 'FG3M', 2),
  ('FIN2023G1',  3, 'MIN', 43), ('FIN2023G1',  3, 'PTS', 14), ('FIN2023G1',  3, 'REB', 13), ('FIN2023G1',  3, 'AST',  1), ('FIN2023G1',  3, 'FG3M', 2),
  ('FIN2023G1',  4, 'MIN', 36), ('FIN2023G1',  4, 'PTS', 16), ('FIN2023G1',  4, 'REB',  6), ('FIN2023G1',  4, 'AST',  1), ('FIN2023G1',  4, 'FG3M', 0),
  ('FIN2023G1',  5, 'MIN', 36), ('FIN2023G1',  5, 'PTS',  7), ('FIN2023G1',  5, 'REB',  3), ('FIN2023G1',  5, 'AST',  0), ('FIN2023G1',  5, 'FG3M', 1),
  ('FIN2023G1',  6, 'MIN', 21), ('FIN2023G1',  6, 'PTS', 10), ('FIN2023G1',  6, 'REB',  5), ('FIN2023G1',  6, 'AST',  2), ('FIN2023G1',  6, 'FG3M', 2),
  ('FIN2023G1',  7, 'MIN',  8), ('FIN2023G1',  7, 'PTS',  0), ('FIN2023G1',  7, 'REB',  1), ('FIN2023G1',  7, 'AST',  0), ('FIN2023G1',  7, 'FG3M', 0),
  ('FIN2023G1',  8, 'MIN', 38), ('FIN2023G1',  8, 'PTS', 13), ('FIN2023G1',  8, 'REB',  7), ('FIN2023G1',  8, 'AST',  7), ('FIN2023G1',  8, 'FG3M', 1),
  ('FIN2023G1',  9, 'MIN', 40), ('FIN2023G1',  9, 'PTS', 26), ('FIN2023G1',  9, 'REB', 13), ('FIN2023G1',  9, 'AST',  5), ('FIN2023G1',  9, 'FG3M', 0),
  ('FIN2023G1', 10, 'MIN', 26), ('FIN2023G1', 10, 'PTS', 11), ('FIN2023G1', 10, 'REB',  5), ('FIN2023G1', 10, 'AST',  5), ('FIN2023G1', 10, 'FG3M', 3),
  ('FIN2023G1', 11, 'MIN', 25), ('FIN2023G1', 11, 'PTS',  3), ('FIN2023G1', 11, 'REB',  4), ('FIN2023G1', 11, 'AST',  0), ('FIN2023G1', 11, 'FG3M', 1),
  ('FIN2023G1', 12, 'MIN', 21), ('FIN2023G1', 12, 'PTS',  0), ('FIN2023G1', 12, 'REB',  5), ('FIN2023G1', 12, 'AST',  3), ('FIN2023G1', 12, 'FG3M', 0),
  ('FIN2023G1', 13, 'MIN', 38), ('FIN2023G1', 13, 'PTS', 19), ('FIN2023G1', 13, 'REB',  2), ('FIN2023G1', 13, 'AST',  5), ('FIN2023G1', 13, 'FG3M', 5),
  ('FIN2023G1', 14, 'MIN', 21), ('FIN2023G1', 14, 'PTS',  3), ('FIN2023G1', 14, 'REB',  1), ('FIN2023G1', 14, 'AST',  1), ('FIN2023G1', 14, 'FG3M', 1);

-- Game 2 (MIA 111 - DEN 108, Ball Arena)
INSERT INTO player_game_stats (game_id, player_id, stat_code, stat_value) VALUES
  ('FIN2023G2',  1, 'MIN', 41), ('FIN2023G2',  1, 'PTS', 41), ('FIN2023G2',  1, 'REB', 11), ('FIN2023G2',  1, 'AST',  4), ('FIN2023G2',  1, 'FG3M', 2),
  ('FIN2023G2',  2, 'MIN', 38), ('FIN2023G2',  2, 'PTS', 18), ('FIN2023G2',  2, 'REB',  4), ('FIN2023G2',  2, 'AST', 10), ('FIN2023G2',  2, 'FG3M', 3),
  ('FIN2023G2',  3, 'MIN', 26), ('FIN2023G2',  3, 'PTS',  5), ('FIN2023G2',  3, 'REB',  6), ('FIN2023G2',  3, 'AST',  0), ('FIN2023G2',  3, 'FG3M', 1),
  ('FIN2023G2',  4, 'MIN', 38), ('FIN2023G2',  4, 'PTS', 12), ('FIN2023G2',  4, 'REB',  7), ('FIN2023G2',  4, 'AST',  2), ('FIN2023G2',  4, 'FG3M', 2),
  ('FIN2023G2',  5, 'MIN', 36), ('FIN2023G2',  5, 'PTS',  6), ('FIN2023G2',  5, 'REB',  3), ('FIN2023G2',  5, 'AST',  3), ('FIN2023G2',  5, 'FG3M', 1),
  ('FIN2023G2',  6, 'MIN', 27), ('FIN2023G2',  6, 'PTS', 11), ('FIN2023G2',  6, 'REB',  5), ('FIN2023G2',  6, 'AST',  0), ('FIN2023G2',  6, 'FG3M', 1),
  ('FIN2023G2',  7, 'MIN', 15), ('FIN2023G2',  7, 'PTS',  6), ('FIN2023G2',  7, 'REB',  3), ('FIN2023G2',  7, 'AST',  3), ('FIN2023G2',  7, 'FG3M', 0),
  ('FIN2023G2',  8, 'MIN', 40), ('FIN2023G2',  8, 'PTS', 21), ('FIN2023G2',  8, 'REB',  4), ('FIN2023G2',  8, 'AST',  9), ('FIN2023G2',  8, 'FG3M', 2),
  ('FIN2023G2',  9, 'MIN', 40), ('FIN2023G2',  9, 'PTS', 21), ('FIN2023G2',  9, 'REB',  9), ('FIN2023G2',  9, 'AST',  4), ('FIN2023G2',  9, 'FG3M', 0),
  ('FIN2023G2', 10, 'MIN', 23), ('FIN2023G2', 10, 'PTS',  9), ('FIN2023G2', 10, 'REB',  0), ('FIN2023G2', 10, 'AST',  3), ('FIN2023G2', 10, 'FG3M', 2),
  ('FIN2023G2', 11, 'MIN', 21), ('FIN2023G2', 11, 'PTS',  3), ('FIN2023G2', 11, 'REB',  5), ('FIN2023G2', 11, 'AST',  1), ('FIN2023G2', 11, 'FG3M', 1),
  ('FIN2023G2', 12, 'MIN', 29), ('FIN2023G2', 12, 'PTS', 14), ('FIN2023G2', 12, 'REB',  2), ('FIN2023G2', 12, 'AST',  6), ('FIN2023G2', 12, 'FG3M', 4),
  ('FIN2023G2', 13, 'MIN', 31), ('FIN2023G2', 13, 'PTS', 23), ('FIN2023G2', 13, 'REB',  0), ('FIN2023G2', 13, 'AST',  3), ('FIN2023G2', 13, 'FG3M', 4),
  ('FIN2023G2', 14, 'MIN', 17), ('FIN2023G2', 14, 'PTS', 10), ('FIN2023G2', 14, 'REB',  0), ('FIN2023G2', 14, 'AST',  1), ('FIN2023G2', 14, 'FG3M', 2);

-- Game 3 (DEN 109 - MIA 94, Kaseya Center)
INSERT INTO player_game_stats (game_id, player_id, stat_code, stat_value) VALUES
  ('FIN2023G3',  1, 'MIN', 43), ('FIN2023G3',  1, 'PTS', 32), ('FIN2023G3',  1, 'REB', 21), ('FIN2023G3',  1, 'AST', 10), ('FIN2023G3',  1, 'FG3M', 1),
  ('FIN2023G3',  2, 'MIN', 44), ('FIN2023G3',  2, 'PTS', 34), ('FIN2023G3',  2, 'REB', 10), ('FIN2023G3',  2, 'AST', 10), ('FIN2023G3',  2, 'FG3M', 3),
  ('FIN2023G3',  3, 'MIN', 21), ('FIN2023G3',  3, 'PTS',  0), ('FIN2023G3',  3, 'REB',  7), ('FIN2023G3',  3, 'AST',  0), ('FIN2023G3',  3, 'FG3M', 0),
  ('FIN2023G3',  4, 'MIN', 33), ('FIN2023G3',  4, 'PTS', 11), ('FIN2023G3',  4, 'REB', 10), ('FIN2023G3',  4, 'AST',  5), ('FIN2023G3',  4, 'FG3M', 0),
  ('FIN2023G3',  5, 'MIN', 28), ('FIN2023G3',  5, 'PTS',  6), ('FIN2023G3',  5, 'REB',  3), ('FIN2023G3',  5, 'AST',  0), ('FIN2023G3',  5, 'FG3M', 0),
  ('FIN2023G3',  6, 'MIN', 28), ('FIN2023G3',  6, 'PTS',  5), ('FIN2023G3',  6, 'REB',  2), ('FIN2023G3',  6, 'AST',  0), ('FIN2023G3',  6, 'FG3M', 1),
  ('FIN2023G3',  7, 'MIN', 19), ('FIN2023G3',  7, 'PTS', 15), ('FIN2023G3',  7, 'REB',  4), ('FIN2023G3',  7, 'AST',  1), ('FIN2023G3',  7, 'FG3M', 0),
  ('FIN2023G3',  8, 'MIN', 40), ('FIN2023G3',  8, 'PTS', 28), ('FIN2023G3',  8, 'REB',  2), ('FIN2023G3',  8, 'AST',  4), ('FIN2023G3',  8, 'FG3M', 1),
  ('FIN2023G3',  9, 'MIN', 40), ('FIN2023G3',  9, 'PTS', 22), ('FIN2023G3',  9, 'REB', 17), ('FIN2023G3',  9, 'AST',  3), ('FIN2023G3',  9, 'FG3M', 0),
  ('FIN2023G3', 10, 'MIN', 29), ('FIN2023G3', 10, 'PTS',  9), ('FIN2023G3', 10, 'REB',  3), ('FIN2023G3', 10, 'AST',  5), ('FIN2023G3', 10, 'FG3M', 1),
  ('FIN2023G3', 11, 'MIN', 31), ('FIN2023G3', 11, 'PTS', 10), ('FIN2023G3', 11, 'REB',  3), ('FIN2023G3', 11, 'AST',  3), ('FIN2023G3', 11, 'FG3M', 2),
  ('FIN2023G3', 12, 'MIN', 24), ('FIN2023G3', 12, 'PTS',  5), ('FIN2023G3', 12, 'REB',  4), ('FIN2023G3', 12, 'AST',  5), ('FIN2023G3', 12, 'FG3M', 1),
  ('FIN2023G3', 13, 'MIN', 32), ('FIN2023G3', 13, 'PTS',  7), ('FIN2023G3', 13, 'REB',  0), ('FIN2023G3', 13, 'AST',  0), ('FIN2023G3', 13, 'FG3M', 1),
  ('FIN2023G3', 14, 'MIN', 13), ('FIN2023G3', 14, 'PTS',  9), ('FIN2023G3', 14, 'REB',  1), ('FIN2023G3', 14, 'AST',  0), ('FIN2023G3', 14, 'FG3M', 3);

-- Game 4 (DEN 108 - MIA 95, Kaseya Center)
INSERT INTO player_game_stats (game_id, player_id, stat_code, stat_value) VALUES
  ('FIN2023G4',  1, 'MIN', 37), ('FIN2023G4',  1, 'PTS', 23), ('FIN2023G4',  1, 'REB', 12), ('FIN2023G4',  1, 'AST',  4), ('FIN2023G4',  1, 'FG3M', 3),
  ('FIN2023G4',  2, 'MIN', 42), ('FIN2023G4',  2, 'PTS', 15), ('FIN2023G4',  2, 'REB',  3), ('FIN2023G4',  2, 'AST', 12), ('FIN2023G4',  2, 'FG3M', 2),
  ('FIN2023G4',  3, 'MIN', 22), ('FIN2023G4',  3, 'PTS', 11), ('FIN2023G4',  3, 'REB',  3), ('FIN2023G4',  3, 'AST',  0), ('FIN2023G4',  3, 'FG3M', 0),
  ('FIN2023G4',  4, 'MIN', 41), ('FIN2023G4',  4, 'PTS', 27), ('FIN2023G4',  4, 'REB',  7), ('FIN2023G4',  4, 'AST',  6), ('FIN2023G4',  4, 'FG3M', 3),
  ('FIN2023G4',  5, 'MIN', 36), ('FIN2023G4',  5, 'PTS',  7), ('FIN2023G4',  5, 'REB',  4), ('FIN2023G4',  5, 'AST',  2), ('FIN2023G4',  5, 'FG3M', 2),
  ('FIN2023G4',  6, 'MIN', 29), ('FIN2023G4',  6, 'PTS', 21), ('FIN2023G4',  6, 'REB',  4), ('FIN2023G4',  6, 'AST',  2), ('FIN2023G4',  6, 'FG3M', 3),
  ('FIN2023G4',  7, 'MIN', 14), ('FIN2023G4',  7, 'PTS',  1), ('FIN2023G4',  7, 'REB',  1), ('FIN2023G4',  7, 'AST',  0), ('FIN2023G4',  7, 'FG3M', 0),
  ('FIN2023G4',  8, 'MIN', 45), ('FIN2023G4',  8, 'PTS', 25), ('FIN2023G4',  8, 'REB',  7), ('FIN2023G4',  8, 'AST',  7), ('FIN2023G4',  8, 'FG3M', 1),
  ('FIN2023G4',  9, 'MIN', 43), ('FIN2023G4',  9, 'PTS', 20), ('FIN2023G4',  9, 'REB', 11), ('FIN2023G4',  9, 'AST',  3), ('FIN2023G4',  9, 'FG3M', 0),
  ('FIN2023G4', 10, 'MIN', 32), ('FIN2023G4', 10, 'PTS', 13), ('FIN2023G4', 10, 'REB',  3), ('FIN2023G4', 10, 'AST',  7), ('FIN2023G4', 10, 'FG3M', 1),
  ('FIN2023G4', 11, 'MIN', 32), ('FIN2023G4', 11, 'PTS', 11), ('FIN2023G4', 11, 'REB',  5), ('FIN2023G4', 11, 'AST',  1), ('FIN2023G4', 11, 'FG3M', 1),
  ('FIN2023G4', 12, 'MIN', 18), ('FIN2023G4', 12, 'PTS',  0), ('FIN2023G4', 12, 'REB',  5), ('FIN2023G4', 12, 'AST',  0), ('FIN2023G4', 12, 'FG3M', 0),
  ('FIN2023G4', 13, 'MIN', 18), ('FIN2023G4', 13, 'PTS',  2), ('FIN2023G4', 13, 'REB',  0), ('FIN2023G4', 13, 'AST',  1), ('FIN2023G4', 13, 'FG3M', 0),
  ('FIN2023G4', 14, 'MIN', 25), ('FIN2023G4', 14, 'PTS', 12), ('FIN2023G4', 14, 'REB',  3), ('FIN2023G4', 14, 'AST',  1), ('FIN2023G4', 14, 'FG3M', 2);

COMMIT;
