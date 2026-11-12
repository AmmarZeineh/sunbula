#!/usr/bin/env bash
# Backs up a hosted database (Supabase) to this computer. Supabase's free plan keeps no backups
# you can download, so run this regularly (weekly at least) from your Mac. Needs Docker only:
# pg_dump runs in a container, so no local Postgres install and no version mismatch.
#
# Usage: deploy/scripts/backup-remote.sh
#   The connection URL is read from ~/.sunbula/db-url (one line, chmod 600), the Supabase
#   *session pooler* URL. Dumps go to ~/sunbula-backups (override with BACKUP_DIR).
# Restore into a database: pg_restore --no-owner --no-privileges -d <url> <file.dump>
set -euo pipefail

url_file=${SUNBULA_DB_URL_FILE:-$HOME/.sunbula/db-url}
[[ -f "$url_file" ]] || {
  echo "Put the Supabase session pooler URL in $url_file (chmod 600)." >&2
  exit 1
}
url=$(tr -d '[:space:]' <"$url_file")
# The API's URL may carry Prisma-only settings that pg_dump (libpq) rejects; drop them.
url=$(printf '%s' "$url" |
  sed -E 's/([?&])(connection_limit|pool_timeout|pgbouncer|schema)=[^&]*/\1/g; s/&&+/\&/g; s/[?&]+$//; s/\?&/?/')
dir=${BACKUP_DIR:-$HOME/sunbula-backups}
mkdir -p "$dir"
file="$dir/sunbula-$(date -u +%Y%m%dT%H%M%SZ).dump"

# Only the app's schema: Supabase's own schemas (auth, storage, ...) are not ours to restore.
# The URL goes in through the environment so it never shows in the process list.
docker run --rm -e DB_URL="$url" postgres:18-alpine \
  sh -c 'pg_dump "$DB_URL" --schema=public --no-owner --no-privileges --format=custom' \
  >"$file.partial"
mv "$file.partial" "$file"
chmod 600 "$file"
echo "Backup written: $file ($(du -h "$file" | cut -f1))"
