#!/usr/bin/env bash
# Runs the offline-class journey (integration_test/offline_class_test.dart) on a
# simulator or emulator against the local API stack, then checks that the server
# queued exactly one recitation and one absence notification for the journey's
# circle.
#
# Usage: tool/run_journey.sh <device-id>   (ids: flutter devices)
#
# Starts the stack (docker compose --profile app) and creates or updates the
# journey's admin, JOURNEY_ADMIN_PHONE / JOURNEY_ADMIN_PASSWORD (local defaults
# below). Every run seeds new accounts, so runs never collide.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <device-id>   (see: flutter devices)" >&2
  exit 64
fi
device=$1

cd "$(dirname "$0")/.."
repo=$(cd ../.. && pwd)
admin_phone=${JOURNEY_ADMIN_PHONE:-+963930000001}
admin_password=${JOURNEY_ADMIN_PASSWORD:-journey-admin-1}
compose=(docker compose -f "$repo/docker-compose.yml" --profile app)

"${compose[@]}" up -d --wait api
"${compose[@]}" exec -T api node dist/src/cli/create-admin.js \
  --phone "$admin_phone" --password "$admin_password" --name 'مشرف الرحلة' >/dev/null

log=$(mktemp)
trap 'rm -f "$log"' EXIT
# Android emulators reach the host as 10.0.2.2, which the app's debug default
# already uses; nothing else needs API_BASE_URL.
flutter test integration_test/offline_class_test.dart --no-pub -d "$device" \
  --dart-define=JOURNEY_ADMIN_PHONE="$admin_phone" \
  --dart-define=JOURNEY_ADMIN_PASSWORD="$admin_password" | tee "$log"

circle=$(grep -o 'JOURNEY_CIRCLE=[0-9a-f-]*' "$log" | tail -1 | cut -d= -f2)
if [[ -z $circle ]]; then
  echo "The journey printed no circle id." >&2
  exit 1
fi
queued=$("${compose[@]}" exec -T postgres psql -U sunbula -d sunbula -tA -c \
  "select type || ' ' || count(*) from \"OutboxEvent\"
   where payload->>'circleId' = '$circle' group by type order by type::text")
expected=$'ABSENCE_RECORDED 1\nRECITATION_RECORDED 1'
if [[ $queued != "$expected" ]]; then
  printf 'Outbox for circle %s:\n%s\nexpected:\n%s\n' "$circle" "$queued" "$expected" >&2
  exit 1
fi
echo "Outbox: one RECITATION_RECORDED and one ABSENCE_RECORDED for circle $circle."
