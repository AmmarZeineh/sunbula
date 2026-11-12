// Vercel entry: the whole API as one function (see vercel.json and docs/deploy-vercel.md).
// The code is the tsc build in dist/ (`pnpm build`), which keeps the decorator metadata
// NestJS needs for dependency injection. CommonJS like the build output, hence require.
// eslint-disable-next-line @typescript-eslint/no-require-imports
module.exports = require('../dist/src/serverless.js').default;
