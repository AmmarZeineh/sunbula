#!/usr/bin/env bash
# Runs the dashboard's end-to-end test (e2e/dashboard.spec.ts) in the installed Google Chrome
# against the local API stack: sign-in, a mosque and its code, deactivation and a transfer
# code, an account's new code, a new admin and their first sign-in.
#
# Usage: tool/run_e2e.sh
#
# Starts the stack (docker compose --profile app) and creates or resets a THROWAWAY owner admin,
# E2E_ADMIN_PHONE / E2E_ADMIN_PASSWORD (local defaults below). Never point it at production:
# the production owner admin is created by the owner alone. Every run uses new phone numbers.
set -euo pipefail

cd "$(dirname "$0")/.."
repo=$(cd ../.. && pwd)
export E2E_ADMIN_PHONE=${E2E_ADMIN_PHONE:-+963930000002}
export E2E_ADMIN_PASSWORD=${E2E_ADMIN_PASSWORD:-e2e-owner-admin-1}
compose=(docker compose -f "$repo/docker-compose.yml" --profile app)

"${compose[@]}" up -d --wait --build api
"${compose[@]}" exec -T api node dist/src/cli/create-admin.js \
  --phone "$E2E_ADMIN_PHONE" --password "$E2E_ADMIN_PASSWORD" --name 'مشرف الاختبار' >/dev/null

pnpm exec playwright test "$@"
