#!/usr/bin/env bash
# Checks the golden tests against test/goldens on Linux in Docker.
# Diff images of a failure land in build/golden_failures.
set -euo pipefail
exec "$(dirname "$0")/goldens_in_docker.sh" check
