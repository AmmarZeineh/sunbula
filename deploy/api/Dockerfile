# syntax=docker/dockerfile:1
# Build from the repository root: docker build -f deploy/api/Dockerfile -t sunbula-api .
# It lives outside apps/api so that Vercel, which deploys apps/api as a function, does not
# mistake the API for a container app.
# Both stages use the same base so the Prisma engines generated at build time match the runtime.

FROM node:26-bookworm-slim AS build
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*
WORKDIR /repo
# pnpm at the exact version pinned by the root packageManager field (Node 26 ships no corepack).
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN npm install -g "$(node -p "require('./package.json').packageManager")" \
  && npm cache clean --force
# The pnpm store lives in a BuildKit cache; fetching from the lockfile alone keeps this layer
# cached across source edits.
ENV npm_config_store_dir=/pnpm/store
RUN --mount=type=cache,id=sunbula-pnpm-store,target=/pnpm/store \
  pnpm fetch --frozen-lockfile --ignore-scripts
COPY tsconfig.base.json ./
COPY packages ./packages
COPY apps/api ./apps/api
RUN --mount=type=cache,id=sunbula-pnpm-store,target=/pnpm/store \
  pnpm install --offline --frozen-lockfile
RUN pnpm --filter api build
# A self-contained copy of the api with production dependencies only. Its postinstall would
# generate the Prisma client into the workspace, so generate it inside /out instead.
RUN --mount=type=cache,id=sunbula-pnpm-store,target=/pnpm/store \
  pnpm --filter api deploy --prod --ignore-scripts /out \
  && cp -r apps/api/dist /out/dist \
  && cd /out && node_modules/.bin/prisma generate
# Keep only what runs: drop sources, tests and tooling config from the api and the workspace
# packages (licence notices stay).
RUN cd /out \
  && rm -rf src test Dockerfile README.md jest.config.js openapi.json .swcrc tsconfig*.json \
  && cd node_modules/.pnpm/contracts@file+packages+contracts/node_modules/contracts \
  && rm -rf src tsconfig*.json \
  && cd /out/node_modules/.pnpm/quran-data@file+packages+quran-data/node_modules/quran-data \
  && rm -rf src test HAFIZ-REVIEW.md README.md jest.config.js tsconfig*.json

FROM node:26-bookworm-slim AS runtime
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /out ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --start-period=20s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:'+(process.env.PORT||3000)+'/api/v1/health').then(r=>process.exit(r.ok?0:1),()=>process.exit(1))"]
CMD ["node", "dist/src/main.js"]
