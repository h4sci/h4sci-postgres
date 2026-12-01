# h4sci-postgres

A tiny, container-based Postgres playground for the Hacking for Science
teaching example. Run it locally, break it, move it to a server later.

Everything here is designed to work the same on a laptop as on a Hetzner
VPS — same `docker compose up`, same ports, same SQL.

## What's inside

```
.
├── docker-compose.yml     # one service: postgres:16.6-bookworm
├── .env.example           # copy to .env and edit
├── init/                  # SQL run once, in order, on first boot
│   ├── 01_schema.sql      # 3NF NBA schema
│   ├── 02_seed.sql        # real NBA data (2022-23 season, 2023 Finals)
│   ├── 03_views.sql       # long -> wide box score view
│   ├── 04_playbyplay.sql  # JSONB timeseries example
│   └── 05_roles.sql       # granular access: coach vs. analyst roles
├── scripts/
│   ├── connect.sh         # psql shortcut
│   └── duckdb_attach.sh   # read Postgres from DuckDB
├── slides/                # reveal.js lecture deck
└── docs/SCHEMA.md         # design notes for the 3NF schema
```

## Prerequisites

- Docker Desktop (macOS/Windows) or Docker CE (Linux) running.
- A Postgres client. Any of these works:
  - `psql` — the official client, ships with the `postgresql-client` package.
  - [DuckDB](https://duckdb.org/) — great for ad-hoc analytics; attaches
    to Postgres over the wire.
  - DBeaver, TablePlus, Postico, pgAdmin — all fine.

## Quickstart

```bash
cp .env.example .env            # edit the password at minimum
docker compose up -d            # start the container, run init/*.sql once
docker compose logs -f db       # watch init happen (Ctrl-C to detach)
```

On first boot, every file in `init/` is executed by Postgres in
alphabetical order. Edits to those files after the first boot have no
effect — the container ignores them because `pgdata` already exists.
To re-run init from scratch:

```bash
docker compose down -v          # drops the named volume (destroys data!)
docker compose up -d
```

## Connect

```bash
./scripts/connect.sh                                 # opens psql inside the container
psql postgresql://h4sci:changeme@localhost:5432/nba  # from the host
```

A quick smoke test:

```sql
SELECT abbr, name, city FROM teams ORDER BY abbr LIMIT 5;
SELECT * FROM v_player_game_box WHERE game_id = 'FIN2023G5' ORDER BY pts DESC NULLS LAST;
```

## From laptop to server

The `docker-compose.yml` is deployment-agnostic. On a Hetzner VPS:

1. Install Docker CE, copy this folder over, `cp .env.example .env`.
2. Open port 5432 only to your VPN subnet, not to the public internet.
   (Postgres on a public IP will be attacked within minutes.)
3. `docker compose up -d`.
4. Point your laptop client at `vps.example:5432` through the VPN.

The same compose file runs both places. That is the point.

## Slides

The lecture deck lives in `slides/`:

```bash
python3 -m http.server --directory slides 8000
# open http://localhost:8000
```

### Publishing to GitHub Pages

The repo ships a workflow at `.github/workflows/pages.yml` that
publishes `slides/` as the Pages site on every push to `main`.
One-time setup in GitHub:

1. Push the repo (see the remote on `origin`).
2. GitHub → **Settings → Pages → Build and deployment**.
3. **Source**: *GitHub Actions*.
4. Push to `main`; the workflow runs and the deck is live at
   `https://h4sci.github.io/h4sci-postgres/`.

Everything inside `slides/` is a static single-page site — all
assets load from jsdelivr and Google Fonts — so no build step
is needed. The workflow only re-runs when `slides/**` changes.
