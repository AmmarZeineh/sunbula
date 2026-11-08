import { Controller, Get } from '@nestjs/common';
import request from 'supertest';
import { createAdmin } from '../../src/cli/create-admin';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { CurrentActor } from '../../src/shared/presentation/current-actor.decorator';
import { bearer, login, seedAccount, seedLoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/** Test-only route guarded by the admin rule. */
@Controller('test/admin-only')
class AdminOnlyController {
  constructor(private readonly access: AccessPolicy) {}

  @Get()
  async get(@CurrentActor() actor: Actor): Promise<{ ok: true }> {
    await this.access.assertPlatformAdmin(actor);
    return { ok: true };
  }
}

describe('/me and access policy', () => {
  let t: TestApp;

  beforeAll(async () => {
    t = await createTestApp({ controllers: [AdminOnlyController] });
  });
  afterAll(async () => {
    await t.close();
  });

  const http = () => request(t.app.getHttpServer());

  it('non-admin calling an admin-only route → 403 NOT_ALLOWED', async () => {
    const user = await seedLoggedIn(t, '+963944200001');
    const r = await http().get('/api/v1/test/admin-only').set(bearer(user.accessToken)).expect(403);
    expect(r.body).toEqual({ error: { code: 'NOT_ALLOWED', message: expect.any(String) } });
  });

  it('admin calling an admin-only route → 200', async () => {
    const admin = await seedLoggedIn(t, '+963944200002', { isPlatformAdmin: true });
    await http().get('/api/v1/test/admin-only').set(bearer(admin.accessToken)).expect(200);
  });

  it('GET /me for a fresh admin → roles [{ role: ADMIN }]', async () => {
    const admin = await seedLoggedIn(t, '+963944200003', { isPlatformAdmin: true });
    const r = await http().get('/api/v1/me').set(bearer(admin.accessToken)).expect(200);
    expect(r.body).toEqual({
      accountId: admin.accountId,
      phone: '+963944200003',
      fullName: null,
      roles: [{ role: 'ADMIN' }],
    });
  });

  it('PATCH /me renames the caller (trimmed) and answers with the /me body', async () => {
    const user = await seedLoggedIn(t, '+963944200013', { fullName: 'Old Name' });
    const r = await http()
      .patch('/api/v1/me')
      .set(bearer(user.accessToken))
      .send({ fullName: '  New Name  ' })
      .expect(200);
    expect(r.body).toEqual({
      accountId: user.accountId,
      phone: '+963944200013',
      fullName: 'New Name',
      roles: [],
    });
    const me = await http().get('/api/v1/me').set(bearer(user.accessToken)).expect(200);
    expect(me.body.fullName).toBe('New Name');
  });

  it('PATCH /me with an empty, 121-character or missing name → 400 VALIDATION_FAILED', async () => {
    const user = await seedLoggedIn(t, '+963944200014', { fullName: 'Kept Name' });
    for (const body of [{ fullName: '   ' }, { fullName: 'x'.repeat(121) }, {}]) {
      const r = await http()
        .patch('/api/v1/me')
        .set(bearer(user.accessToken))
        .send(body)
        .expect(400);
      expect(r.body.error.code).toBe('VALIDATION_FAILED');
    }
    const row = await t.prisma.account.findUniqueOrThrow({ where: { id: user.accountId } });
    expect(row.fullName).toBe('Kept Name');
  });

  it('PATCH /me without a token → 401 UNAUTHENTICATED', async () => {
    const r = await http().patch('/api/v1/me').send({ fullName: 'X' }).expect(401);
    expect(r.body.error.code).toBe('UNAUTHENTICATED');
  });

  it('GET /me for an account without roles → roles []', async () => {
    const user = await seedLoggedIn(t, '+963944200004');
    const r = await http().get('/api/v1/me').set(bearer(user.accessToken)).expect(200);
    expect(r.body.roles).toEqual([]);
  });

  it('GET /me without a token → 401 UNAUTHENTICATED', async () => {
    const r = await http().get('/api/v1/me').expect(401);
    expect(r.body.error.code).toBe('UNAUTHENTICATED');
  });

  it('POST /me/password → 204, old refresh tokens revoked, new password logs in', async () => {
    const user = await seedLoggedIn(t, '+963944200005');
    await http()
      .post('/api/v1/me/password')
      .set(bearer(user.accessToken))
      .send({ currentPassword: user.password, newPassword: 'brand-new-pass' })
      .expect(204);

    const refreshed = await http()
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: user.refreshToken })
      .expect(401);
    expect(refreshed.body.error.code).toBe('INVALID_REFRESH_TOKEN');
    const old = await http()
      .post('/api/v1/auth/login')
      .send({ phone: user.phone, password: user.password })
      .expect(401);
    expect(old.body.error.code).toBe('INVALID_CREDENTIALS');
    await login(t, user.phone, 'brand-new-pass');
  });

  it('POST /me/password with a wrong current password → 401 INVALID_CREDENTIALS', async () => {
    const user = await seedLoggedIn(t, '+963944200006');
    const r = await http()
      .post('/api/v1/me/password')
      .set(bearer(user.accessToken))
      .send({ currentPassword: 'not-the-password', newPassword: 'brand-new-pass' })
      .expect(401);
    expect(r.body.error.code).toBe('INVALID_CREDENTIALS');
    await login(t, user.phone, user.password);
  });

  it('POST /me/password with a too-short new password → 400 PASSWORD_TOO_SHORT', async () => {
    const user = await seedLoggedIn(t, '+963944200007');
    const r = await http()
      .post('/api/v1/me/password')
      .set(bearer(user.accessToken))
      .send({ currentPassword: user.password, newPassword: 'short' })
      .expect(400);
    expect(r.body.error.code).toBe('PASSWORD_TOO_SHORT');
  });

  it('POST /me/password with a missing field → 400 VALIDATION_FAILED', async () => {
    const user = await seedLoggedIn(t, '+963944200008');
    const r = await http()
      .post('/api/v1/me/password')
      .set(bearer(user.accessToken))
      .send({ currentPassword: user.password })
      .expect(400);
    expect(r.body.error.code).toBe('VALIDATION_FAILED');
  });

  describe('create-admin CLI', () => {
    it('creates a platform admin who can log in and sees the ADMIN role', async () => {
      const accountId = await createAdmin(t.app, [
        '--phone',
        '0944 200 009',
        '--password',
        'admin-password',
        '--name',
        'Platform Admin',
      ]);
      const row = await t.prisma.account.findUniqueOrThrow({ where: { phone: '+963944200009' } });
      expect(row).toMatchObject({
        id: accountId,
        isPlatformAdmin: true,
        fullName: 'Platform Admin',
      });

      const tokens = await login(t, '+963944200009', 'admin-password');
      const me = await http().get('/api/v1/me').set(bearer(tokens.accessToken)).expect(200);
      expect(me.body.roles).toEqual([{ role: 'ADMIN' }]);
    });

    it('promotes an existing account and keeps a single row and its name', async () => {
      const existing = await seedAccount(t, '+963944200010', { fullName: 'Own Name' });
      const accountId = await createAdmin(t.app, [
        '--phone=+963 944 200 010',
        '--password=admin-password',
        '--name=Platform Admin',
      ]);
      expect(accountId).toBe(existing.accountId);
      expect(await t.prisma.account.count({ where: { phone: '+963944200010' } })).toBe(1);
      expect(await t.prisma.account.findUniqueOrThrow({ where: { id: accountId } })).toMatchObject({
        isPlatformAdmin: true,
        fullName: 'Own Name',
      });
    });

    it('rejects a too-short password with PASSWORD_TOO_SHORT and writes nothing', async () => {
      await expect(
        createAdmin(t.app, ['--phone', '+963944200011', '--password', 'short', '--name', 'A']),
      ).rejects.toMatchObject({ code: 'PASSWORD_TOO_SHORT' });
      expect(await t.prisma.account.count({ where: { phone: '+963944200011' } })).toBe(0);
    });

    it('rejects missing arguments with a usage error', async () => {
      await expect(createAdmin(t.app, ['--phone', '+963944200012'])).rejects.toThrow(/Usage/);
      await expect(
        createAdmin(t.app, ['--phone', '+963944200012', '--password', 'admin-password']),
      ).rejects.toThrow(/--name/);
    });

    it('rejects an empty name with INVALID_NAME and writes nothing', async () => {
      await expect(
        createAdmin(t.app, ['--phone', '+963944200012', '--password=admin-password', '--name=']),
      ).rejects.toMatchObject({ code: 'INVALID_NAME' });
      expect(await t.prisma.account.count({ where: { phone: '+963944200012' } })).toBe(0);
    });
  });
});
