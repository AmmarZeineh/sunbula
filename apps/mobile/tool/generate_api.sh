#!/usr/bin/env bash
# Regenerates packages/sunbula_api (the dart-dio client) from apps/api/openapi.json.
#
# The output is committed. It is deterministic: running this twice changes
# nothing, and CI fails when the committed package differs from a fresh run.
# Needs Node 22+, Java 11+ and the Flutter SDK's dart on PATH.
set -euo pipefail

# The npm wrapper; the generator itself is pinned in openapitools.json.
readonly CLI_VERSION=2.42.0

cd "$(dirname "$0")/.."
readonly SPEC=../api/openapi.json
readonly OUT=packages/sunbula_api

# Start from an empty package so files for removed schemas disappear, keeping
# the files this repository owns (listed in .openapi-generator-ignore).
find "$OUT" -mindepth 1 -maxdepth 1 \
  ! -name pubspec.yaml ! -name .openapi-generator-ignore \
  -exec rm -rf {} +

# No enumUnknownDefaultCase: with it, every one-value enum of a oneOf variant
# (the account roles) accepts any value, and the first variant wins. An enum
# value this client does not know fails the answer's parsing instead, which
# the outbox counts as delivered (lib/core/sync/outbox_sender.dart).
npx --yes "@openapitools/openapi-generator-cli@${CLI_VERSION}" generate \
  --input-spec "$SPEC" \
  --generator-name dart-dio \
  --output "$OUT" \
  --additional-properties=pubName=sunbula_api,pubLibrary=sunbula_api \
  --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false \
  > /dev/null

dart pub get > /dev/null
(cd "$OUT" && dart run build_runner build --delete-conflicting-outputs > /dev/null)
dart format "$OUT" > /dev/null
