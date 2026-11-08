import request from 'supertest';
import {
  PASSWORD_HASHER,
  type PasswordHasher,
} from '../../src/modules/identity/application/password-hasher.port';
import { newId } from '../../src/shared/domain/ids';
import type { TestApp } from './test-app';

export const DEFAULT_PASSWORD = 'sunbula-pass';

export interface SeededAccount {
  accountId: string;
  phone: string;
  password: string;
}

export interface LoggedIn extends SeededAccount {
  accessToken: string;
  refreshToken: string;
}

export interface SeedOptions {
  password?: string;
  isPlatformAdmin?: boolean;
  /** No name by default, like an account created before names existed. */
  fullName?: string;
}

/** Inserts an account with a real argon2 password hash, bypassing the invite flow. */
export async function seedAccount(
  t: TestApp,
  phone: string,
  options: SeedOptions = {},
): Promise<SeededAccount> {
  const password = options.password ?? DEFAULT_PASSWORD;
  const hasher = t.app.get<PasswordHasher>(PASSWORD_HASHER);
  const row = await t.prisma.account.create({
    data: {
      id: newId(),
      phone,
      fullName: options.fullName ?? null,
      passwordHash: await hasher.hash(password),
      isPlatformAdmin: options.isPlatformAdmin ?? false,
    },
  });
  return { accountId: row.id, phone, password };
}

/** Logs in through POST /auth/login and returns the token pair. */
export async function login(
  t: TestApp,
  phone: string,
  password = DEFAULT_PASSWORD,
): Promise<{ accessToken: string; refreshToken: string }> {
  const r = await request(t.app.getHttpServer())
    .post('/api/v1/auth/login')
    .send({ phone, password })
    .expect(200);
  return r.body as { accessToken: string; refreshToken: string };
}

/** Seeds an account and logs it in. */
export async function seedLoggedIn(
  t: TestApp,
  phone: string,
  options: SeedOptions = {},
): Promise<LoggedIn> {
  const account = await seedAccount(t, phone, options);
  return { ...account, ...(await login(t, phone, account.password)) };
}

export function bearer(accessToken: string): { Authorization: string } {
  return { Authorization: `Bearer ${accessToken}` };
}
