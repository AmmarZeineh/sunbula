#!/usr/bin/env bash
# Re-records test/goldens on Linux in Docker. Look at the changed PNGs before
# committing them.
set -euo pipefail
exec "$(dirname "$0")/goldens_in_docker.sh" update
