#!/usr/bin/env bash
# Restores a dump made by backup.sh, REPLACING everything in the production database.
# The API is stopped during the restore and started again afterwards.
#
# Usage: deploy/scripts/restore.sh /var/backups/sunbula/sunbula-YYYYMMDDTHHMMSSZ.dump
set -euo pipefail

dump=${1:?usage: restore.sh <file.dump>}
[[ -f "$dump" ]] || { echo "No such file: $dump" >&2; exit 1; }

repo=$(cd "$(dirname "$0")/../.." && pwd)
cd "$repo"
compose=(docker compose -f deploy/docker-compose.prod.yml)

read -r -p "This replaces ALL production data with $dump. Type RESTORE to continue: " answer
[[ "$answer" == "RESTORE" ]] || { echo "Cancelled."; exit 1; }

"${compose[@]}" stop api
"${compose[@]}" exec -T postgres \
  pg_restore -U sunbula -d sunbula --clean --if-exists --no-owner --single-transaction <"$dump"
"${compose[@]}" start api
echo "Restored $dump."
