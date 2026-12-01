#!/usr/bin/env bash
# Open psql inside the running container. No local psql needed.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
  # shellcheck disable=SC1091
  set -a; source .env; set +a
fi

USER="${POSTGRES_USER:-h4sci}"
DB="${POSTGRES_DB:-nba}"

exec docker compose exec db psql -U "$USER" -d "$DB"
