# syntax=docker/dockerfile:1
# The public entry point: Caddy with the admin dashboard's static build baked in.
# Build from the repository root: docker build -f deploy/caddy/Dockerfile .
# Caddy terminates HTTPS (certificates from Let's Encrypt), serves the dashboard and sends /api/*
# to the API, so the dashboard and the API share one origin (no CORS), as the admin spec requires.

FROM node:26-bookworm-slim AS build
WORKDIR /repo
# pnpm at the exact version pinned by the root packageManager field (Node 26 ships no corepack).
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN npm install -g "$(node -p "require('./package.json').packageManager")" \
  && npm cache clean --force
ENV npm_config_store_dir=/pnpm/store
RUN --mount=type=cache,id=sunbula-pnpm-store,target=/pnpm/store \
  pnpm fetch --frozen-lockfile --ignore-scripts
COPY tsconfig.base.json ./
COPY packages/contracts ./packages/contracts
COPY apps/admin ./apps/admin
# Only the dashboard and what it imports; no install scripts are needed for a static build.
RUN --mount=type=cache,id=sunbula-pnpm-store,target=/pnpm/store \
  pnpm install --offline --frozen-lockfile --ignore-scripts --filter admin...
RUN pnpm --filter admin build

FROM caddy:2.10.2-alpine AS runtime
COPY deploy/caddy/Caddyfile /etc/caddy/Caddyfile
COPY --from=build /repo/apps/admin/dist /srv/admin
