import { execFileSync } from 'node:child_process';
import { randomBytes } from 'node:crypto';
import path from 'node:path';
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { PrismaClient } from '@prisma/client';
import { Client } from 'pg';
import { configureApp } from '../../src/configure-app';
import { AppModule } from '../../src/app.module';

export interface TestApp {
  app: INestApplication;
  prisma: PrismaClient;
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

/**
 * Boots the real AppModule against an isolated database inside the per-run
 * Testcontainers Postgres (see global-setup.ts). Reused by every e2e test.
 */
export async function createTestApp(): Promise<TestApp> {
  const adminUrl = process.env['TEST_PG_ADMIN_URL'];
  if (!adminUrl) throw new Error('TEST_PG_ADMIN_URL missing: run via the e2e Jest project');

  const db = await createIsolatedDatabase(adminUrl);
  execFileSync('pnpm', ['exec', 'prisma', 'migrate', 'deploy'], {
    cwd: apiRoot,
    env: { ...process.env, DATABASE_URL: db.url },
    stdio: 'pipe',
  });
  process.env['DATABASE_URL'] = db.url;

  const prisma = new PrismaClient({ datasources: { db: { url: db.url } } });
  const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
  const app = moduleRef.createNestApplication();
  configureApp(app);
  await app.init();

  return {
    app,
    prisma,
    async close() {
      await app.close();
      await prisma.$disconnect();
      await db.drop();
    },
  };
}
