import { PostgreSqlContainer, type StartedPostgreSqlContainer } from '@testcontainers/postgresql';

declare global {
  var __SUNBULA_PG__: StartedPostgreSqlContainer | undefined;
}

/** Starts one Postgres container per Jest run; each test file gets its own database. */
export default async function globalSetup(): Promise<void> {
  const container = await new PostgreSqlContainer('postgres:16-alpine').start();
  globalThis.__SUNBULA_PG__ = container;
  process.env['TEST_PG_ADMIN_URL'] = container.getConnectionUri();
}
