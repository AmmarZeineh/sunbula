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
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    exclude: { path: ['/dist/', '/generated/'] },
    tsPreCompilationDeps: true,
  },
};
