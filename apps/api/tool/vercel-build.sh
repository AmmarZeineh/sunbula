#!/bin/sh
# Vercel build (vercel.json buildCommand): compile with tsc (keeps NestJS's decorator metadata),
# then apply pending migrations when MIGRATION_DATABASE_URL is set. Set that variable for the
# Production environment only, so preview builds never touch the database. It is the Supabase
# session pooler URL: migrations cannot run through the transaction pooler the API uses.
set -eu
pnpm build
if [ -n "${MIGRATION_DATABASE_URL:-}" ]; then
  DATABASE_URL="$MIGRATION_DATABASE_URL" pnpm exec prisma migrate deploy
else
  echo "MIGRATION_DATABASE_URL is not set: skipping migrations."
fi
