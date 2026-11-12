/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    {
      name: 'domain-is-pure',
      comment: 'Domain code must not depend on frameworks, Prisma, or outer layers.',
      severity: 'error',
      from: { path: 'src/.*/?domain/' },
      to: {
        path: [
          '^@nestjs',
          '^@prisma',
          'node_modules/@nestjs',
          'node_modules/@prisma',
          'infrastructure',
          'presentation',
        ],
      },
    },
    {
      name: 'application-no-infra',
      comment: 'Application code must not depend on infrastructure or presentation.',
      severity: 'error',
      from: { path: 'src/.*/?application/' },
      to: { path: ['infrastructure', 'presentation'] },
    },
    {
      name: 'no-cross-module-internals',
      comment:
        'A module may only import another module via modules/B/index.ts or modules/B/application/*.port.ts.',
      severity: 'error',
      from: { path: 'src/modules/([^/]+)/' },
      to: {
        path: 'src/modules/([^/]+)/',
        pathNot: [
          'src/modules/$1/',
          'src/modules/[^/]+/index\\.ts$',
          'src/modules/[^/]+/application/[^/]+\\.port\\.ts$',
        ],
      },
    },
    {
      name: 'admin-features-are-separate',
      comment: 'A dashboard feature may not import another feature; shared code lives in core.',
      severity: 'error',
      from: { path: '^apps/admin/src/features/([^/]+)/' },
      to: { path: '^apps/admin/src/features/([^/]+)/', pathNot: '^apps/admin/src/features/$1/' },
    },
    {
      name: 'admin-api-client-behind-feature-api',
      comment: "Pages never call the API client directly: only each feature's api.ts and core do.",
      severity: 'error',
      from: {
        path: '^apps/admin/src/',
        pathNot: [
          '^apps/admin/src/core/',
          '^apps/admin/src/features/[^/]+/api\\.ts$',
          '\\.test\\.tsx?$',
        ],
      },
      to: { path: '^apps/admin/src/core/api/client\\.ts$' },
    },
    {
      name: 'admin-core-not-features',
      comment: 'Core code does not depend on features.',
      severity: 'error',
      from: { path: '^apps/admin/src/core/' },
      to: { path: '^apps/admin/src/features/' },
    },
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    exclude: { path: ['/dist/', '/generated/'] },
    tsPreCompilationDeps: true,
  },
};
