#!/usr/bin/env bash
# Dumps the production database to $BACKUP_DIR (deploy/.env) and deletes dumps older than
# $BACKUP_KEEP_DAYS days. Run nightly from cron (see docs/deploy.md). A dump left on the same
# server does not survive losing the server: copy the folder somewhere else as well.
#
# Usage: deploy/scripts/backup.sh
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
cd "$repo"
set -a
# shellcheck disable=SC1091
. deploy/.env
set +a
dir=${BACKUP_DIR:-/var/backups/sunbula}
keep=${BACKUP_KEEP_DAYS:-14}

mkdir -p "$dir"
file="$dir/sunbula-$(date -u +%Y%m%dT%H%M%SZ).dump"
# Custom format: compressed, and restorable table by table with pg_restore.
docker compose -f deploy/docker-compose.prod.yml exec -T postgres \
  pg_dump -U sunbula -d sunbula --format=custom >"$file.partial"
mv "$file.partial" "$file"
chmod 600 "$file"
find "$dir" -name 'sunbula-*.dump' -mtime +"$keep" -delete
echo "Backup written: $file ($(du -h "$file" | cut -f1))"
