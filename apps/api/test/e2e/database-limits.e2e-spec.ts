import { Logger } from '@nestjs/common';
import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import { bearer, seedAccount } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

describe('interactive transaction limits', () => {
  let t: TestApp;
  beforeAll(async () => {
    // Every transaction outlives a 1 ms timeout, so Prisma rolls it back (P2028).
    process.env['DB_TX_TIMEOUT_MS'] = '1';
    t = await createTestApp();
  });
  afterAll(async () => {
    delete process.env['DB_TX_TIMEOUT_MS'];
    await t.close();
  });

  it('answers a transaction that ran out of time with 503 TRY_AGAIN and writes nothing', async () => {
    const logged = jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
    const admin = await seedAccount(t, '+963944900000', { isPlatformAdmin: true });
    const token = await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(admin.accountId);
    const r = await request(t.app.getHttpServer())
      .post('/api/v1/admin/mosques')
      .set(bearer(token))
      .send({ name: 'Al-Noor', managerPhone: '+963944900001', managerName: 'Manager' });
    expect(r.status).toBe(503);
    expect(r.body).toEqual({
      error: { code: 'TRY_AGAIN', message: 'The server is busy, try again' },
    });
    expect(await t.prisma.mosque.count()).toBe(0);
    expect(await t.prisma.account.count({ where: { phone: '+963944900001' } })).toBe(0);
    // The cause is logged for the operators, never sent.
    expect(logged).toHaveBeenCalledTimes(1);
    logged.mockRestore();
  });
});
