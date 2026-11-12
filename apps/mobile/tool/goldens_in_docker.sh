#!/usr/bin/env bash
# Runs the golden tests (tagged `golden`) on Linux in Docker, where goldens are
# canonical: CI runs on ubuntu, and macOS rasterizes glyphs differently.
#
# Usage: goldens_in_docker.sh check|update
# Prefer the wrappers tool/check_goldens.sh and tool/update_goldens.sh.
#
# The container works on a copy of apps/mobile, so pub, build_runner and the
# test run never write Linux paths into this checkout. Only the PNGs travel
# back: `update` writes test/goldens, and a failed `check` leaves the diff
# images in build/golden_failures.
#
# The switched Flutter SDK (with its engine downloads) and the pub cache live in
# named Docker volumes, so only the first run downloads them. Remove the volumes
# (docker volume rm ...) to start clean.
set -euo pipefail

mode="${1:-}"
case "$mode" in
  check) update_flag="" ;;
  update) update_flag="--update-goldens" ;;
  *)
    echo "usage: $0 check|update" >&2
    exit 2
    ;;
esac

cd "$(dirname "$0")/.."
app_dir="$PWD"

# The one Flutter version for the app, shared with CI (.github/workflows/ci.yml).
flutter_version="$(tr -d '[:space:]' < tool/flutter_version)"
# The image only supplies a Linux Flutter checkout, switched to the version above.
readonly IMAGE=ghcr.io/cirruslabs/flutter:3.44.0
# Docker's native architecture by default. The committed goldens were recorded
# on linux/arm64 (Apple silicon); CI's ubuntu runners are x86_64. Set
# GOLDENS_PLATFORM=linux/amd64 to run emulated like CI.
readonly PLATFORM="${GOLDENS_PLATFORM:-linux/$(docker version -f '{{.Server.Arch}}')}"

failures_dir="$app_dir/build/golden_failures"
rm -rf "$failures_dir"
mkdir -p "$failures_dir"

docker run --rm --platform "$PLATFORM" \
  -v "sunbula-flutter-sdk-$flutter_version-${PLATFORM#linux/}:/sdks/flutter" \
  -v sunbula-pub-cache:/root/.pub-cache \
  -v "$app_dir:/src:ro" \
  -v "$app_dir/test/goldens:/goldens" \
  -v "$failures_dir:/failures" \
  -e FLUTTER_VERSION="$flutter_version" \
  -e UPDATE_FLAG="$update_flag" \
  "$IMAGE" bash -euo pipefail -c '
    git config --global --add safe.directory "*"
    cd "$(dirname "$(dirname "$(which flutter)")")"
    if [ "$(git describe --tags --exact-match 2>/dev/null)" != "$FLUTTER_VERSION" ]; then
      git fetch -q --depth 1 origin tag "$FLUTTER_VERSION"
      git checkout -q "$FLUTTER_VERSION"
    fi

    mkdir /work
    tar -C /src -cf - \
      --exclude=./build --exclude=./.dart_tool \
      --exclude=./packages/sunbula_api/.dart_tool \
      --exclude=./.flutter-plugins-dependencies \
      --exclude=./ios/Pods --exclude=./android/.gradle . |
      tar -C /work -xf -
    cd /work

    flutter --version
    flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    status=0
    flutter test --tags golden $UPDATE_FLAG || status=$?

    if [ -n "$UPDATE_FLAG" ] && [ "$status" -eq 0 ]; then
      rm -f /goldens/*.png
      cp test/goldens/*.png /goldens/
    fi
    find test -path "*/failures/*.png" -exec cp {} /failures/ \;
    exit "$status"
  '
