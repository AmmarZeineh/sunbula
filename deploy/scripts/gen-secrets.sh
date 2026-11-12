#!/usr/bin/env bash
# Prints fresh random values for deploy/.env. Paste them in; they are never written anywhere.
set -euo pipefail
rand() { openssl rand -hex "$1"; }
echo "POSTGRES_PASSWORD=$(rand 24)"
echo "JWT_SECRET=$(rand 32)"
echo "INVITE_PEPPER=$(rand 24)"
