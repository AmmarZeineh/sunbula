import { execFileSync } from 'node:child_process';
import { randomBytes } from 'node:crypto';
import path from 'node:path';
import type { INestApplication, Provider, Type } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { Client } from 'pg';
import { configureApp, configureHttpServer } from '../../src/configure-app';
import { AppModule } from '../../src/app.module';
import { PrismaService } from '../../src/shared/infrastructure/prisma/prisma.service';

export interface TestApp {
  app: INestApplication;
  prisma: PrismaService;
  close(): Promise<void>;
}

const apiRoot = path.resolve(__dirname, '../..');

function withDatabase(adminUrl: string, database: string): string {
  const url = new URL(adminUrl);
  url.pathname = `/${database}`;
  return url.toString();
}

async function createIsolatedDatabase(
  adminUrl: string,
): Promise<{ url: string; drop(): Promise<void> }> {
  const name = `test_${randomBytes(6).toString('hex')}`;
  const admin = new Client({ connectionString: adminUrl });
  await admin.connect();
  await admin.query(`CREATE DATABASE ${name}`);
  await admin.end();
  return {
    url: withDatabase(adminUrl, name),
    async drop() {
      const c = new Client({ connectionString: adminUrl });
      await c.connect();
      await c.query(`DROP DATABASE IF EXISTS ${name} WITH (FORCE)`);
      await c.end();
    },
  };
}

/** Replaces a provider of the real app (e.g. CLOCK with a FixedClock) by a value. */
export interface ProviderOverride {
  provide: string | symbol | Type;
  useValue: unknown;
}

/**
 * Boots the real AppModule against an isolated database inside the per-run
 * Testcontainers Postgres (see global-setup.ts). Reused by every e2e test.
 */
export async function createTestApp(
  options: { providers?: Provider[]; controllers?: Type[]; overrides?: ProviderOverride[] } = {},
): Promise<TestApp> {
  const adminUrl = process.env['TEST_PG_ADMIN_URL'];
  if (!adminUrl) throw new Error('TEST_PG_ADMIN_URL missing: run via the e2e Jest project');

  const db = await createIsolatedDatabase(adminUrl);
  let app: INestApplication | undefined;
  try {
    execFileSync('pnpm', ['exec', 'prisma', 'migrate', 'deploy'], {
      cwd: apiRoot,
      env: { ...process.env, DATABASE_URL: db.url },
      stdio: 'pipe',
    });
    process.env['DATABASE_URL'] = db.url;

    let builder = Test.createTestingModule({
      imports: [AppModule],
      providers: options.providers ?? [],
      controllers: options.controllers ?? [],
    });
    for (const override of options.overrides ?? []) {
      builder = builder.overrideProvider(override.provide).useValue(override.useValue);
    }
    const moduleRef = await builder.compile();
    const created = moduleRef.createNestApplication<NestExpressApplication>();
    app = created;
    configureApp(created);
    configureHttpServer(created);
    await app.init();
  } catch (error) {
    await app?.close();
    await db.drop();
    throw error;
  }

  const running = app;
  return {
    app: running,
    prisma: running.get(PrismaService),
    async close() {
      await running.close();
      await db.drop();
    },
  };
}
