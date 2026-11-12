#!/usr/bin/env bash
# Builds and (re)starts the production stack: pulls the checked-out branch, rebuilds the images,
# applies pending migrations, then restarts the API and Caddy. Safe to re-run; data is kept.
#
# Usage (on the server, from anywhere): deploy/scripts/deploy.sh [--no-pull]
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
cd "$repo"
compose=(docker compose -f deploy/docker-compose.prod.yml)

if [[ ! -f deploy/.env ]]; then
  echo "deploy/.env is missing: cp deploy/.env.example deploy/.env and fill it in." >&2
  exit 1
fi

if [[ "${1:-}" != "--no-pull" ]]; then
  git pull --ff-only
fi

"${compose[@]}" build
# `up` runs migrate first (the API waits for it to finish successfully).
"${compose[@]}" up -d --wait --remove-orphans postgres api caddy
"${compose[@]}" ps

domain=$(grep -E '^DOMAIN=' deploy/.env | cut -d= -f2-)
echo
echo "Deployed. Health: https://${domain}/api/v1/health"
