# syntax=docker/dockerfile:1
# Build from the repository root: docker build -f apps/api/Dockerfile -t sunbula-api .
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
COPY tsconfig.base.json ./
COPY packages ./packages
COPY apps/api ./apps/api
RUN pnpm install --frozen-lockfile
RUN pnpm --filter api build
# A self-contained copy of the api with production dependencies only. Its postinstall would
# generate the Prisma client into the workspace, so generate it inside /out instead.
RUN pnpm --filter api deploy --prod --ignore-scripts /out \
  && cp -r apps/api/dist /out/dist \
  && cd /out && node_modules/.bin/prisma generate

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
