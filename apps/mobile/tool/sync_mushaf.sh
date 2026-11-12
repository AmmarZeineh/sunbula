#!/usr/bin/env bash
# Copies the verified mushaf page data from packages/quran-data/dist into the
# app's assets, with its sha256 file, and checks the copy.
#
# Regenerate the source first with `pnpm --filter quran-data export:mobile`.
# The asset is committed; test/features/mushaf checks it against both sha256
# files, so a stale or edited copy fails the gate.
set -euo pipefail

cd "$(dirname "$0")/.."
readonly SRC=../../packages/quran-data/dist
readonly OUT=assets/mushaf
readonly FILE=mushaf-pages-v1.json

(cd "$SRC" && shasum -a 256 -c "$FILE.sha256" > /dev/null)
mkdir -p "$OUT"
cp "$SRC/$FILE" "$SRC/$FILE.sha256" "$OUT/"
(cd "$OUT" && shasum -a 256 -c "$FILE.sha256")
