import 'reflect-metadata';
import { parseArgs } from 'node:util';
import type { INestApplicationContext } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module';
import { CreateAdminUseCase } from '../modules/identity/application/create-admin.use-case';

const USAGE =
  'Usage: pnpm --filter api cli:create-admin --phone <phone> --password <password> --name <name>';

/**
 * Creates or resets the owner admin for `--phone` (the platform admin nobody can remove),
 * setting `--password`; `--name` names the account unless it already has a name. Run again
 * to reset the owner admin's password: the dashboard cannot.
 * Returns the account id. Kept separate from `main` so tests can run it on a test app.
 */
export async function createAdmin(app: INestApplicationContext, argv: string[]): Promise<string> {
  const { values } = parseArgs({
    args: argv,
    options: { phone: { type: 'string' }, password: { type: 'string' }, name: { type: 'string' } },
    strict: true,
  });
  if (!values.phone || !values.password || values.name === undefined) throw new Error(USAGE);
  return app.get(CreateAdminUseCase).execute({
    phone: values.phone,
    password: values.password,
    fullName: values.name,
  });
}

async function main(): Promise<void> {
  // Standalone application context: the full module graph without an HTTP server.
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    process.stdout.write(`${await createAdmin(app, process.argv.slice(2))}\n`);
  } finally {
    await app.close();
  }
}

if (require.main === module) {
  main().catch((error: unknown) => {
    process.stderr.write(`${error instanceof Error ? error.message : String(error)}\n`);
    process.exitCode = 1;
  });
}
