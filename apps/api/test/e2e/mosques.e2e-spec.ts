import { Controller, Get, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import request from 'supertest';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { CurrentActor } from '../../src/shared/presentation/current-actor.decorator';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/** Test-only mosque-scoped routes: a read (manager only) and a write (manager + writable). */
@Controller('test/mosques/:mosqueId')
class MosqueScopedController {
  constructor(private readonly access: AccessPolicy) {}

  @Get()
  async read(
    @CurrentActor() actor: Actor,
    @Param('mosqueId') mosqueId: string,
  ): Promise<{ ok: true }> {
    await this.access.assertManagerOf(actor, mosqueId);
    return { ok: true };
  }

  @Post()
  @HttpCode(HttpStatus.OK)
  async write(
    @CurrentActor() actor: Actor,
    @Param('mosqueId') mosqueId: string,
  ): Promise<{ ok: true }> {
    await this.access.assertManagerOf(actor, mosqueId);
    await this.access.assertMosqueWritable(mosqueId);
    return { ok: true };
  }
}

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

describe('admin mosques', () => {
  let t: TestApp;
  let admin: LoggedIn;

  beforeAll(async () => {
    t = await createTestApp({ controllers: [MosqueScopedController] });
    admin = await seedLoggedIn(t, '+963944300000', { isPlatformAdmin: true });
  });
  afterAll(async () => {
    await t.close();
  });

  const http = () => request(t.app.getHttpServer());
  const asAdmin = {
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(admin.accessToken)).send(body),
    put: (path: string, body: object) =>
      http().put(`/api/v1${path}`).set(bearer(admin.accessToken)).send(body),
    patch: (path: string, body: object) =>
      http().patch(`/api/v1${path}`).set(bearer(admin.accessToken)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(admin.accessToken)),
  };

  async function rolesOf(accessToken: string): Promise<unknown[]> {
    const r = await http().get('/api/v1/me').set(bearer(accessToken)).expect(200);
    return r.body.roles as unknown[];
  }

  async function createMosque(name: string, managerPhone: string, managerName = 'Ahmad Khalil') {
    const r = await asAdmin.post('/admin/mosques', { name, managerPhone, managerName }).expect(201);
    return r.body as {
      mosque: {
        id: string;
        name: string;
        status: string;
        managerAccountId: string;
        managerPhone: string;
        managerName: string | null;
      };
      invite?: { code: string; expiresAt: string; whatsappUrl: string; message: string };
    };
  }

  async function redeem(phone: string, code: string): Promise<string> {
    const r = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone, code, password: 'manager-pass' })
      .expect(200);
    return (r.body as { accessToken: string }).accessToken;
  }

  it('admin creates a mosque for a new number → invite; after redeem /me shows MANAGER', async () => {
    const created = await createMosque('  Al-Noor  ', '0944 300 001', ' Ahmad Khalil ');

    const account = await t.prisma.account.findUniqueOrThrow({
      where: { phone: '+963944300001' },
    });
    expect(created.mosque).toEqual({
      id: expect.any(String),
      name: 'Al-Noor',
      status: 'ACTIVE',
      managerAccountId: account.id,
      managerPhone: '+963944300001',
      managerName: 'Ahmad Khalil',
      managerJoined: false,
      createdAt: expect.any(String),
      deactivatedAt: null,
    });
    expect(created.invite).toEqual({
      code: expect.any(String),
      expiresAt: expect.any(String),
      whatsappUrl: expect.stringMatching(/^https:\/\/wa\.me\/963944300001\?text=/),
      message: expect.stringContaining(created.invite?.code ?? '?'),
    });

    const token = await redeem('+963 944 300 001', created.invite?.code ?? '');
    expect(await rolesOf(token)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: created.mosque.id,
        mosqueName: 'Al-Noor',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
  });

  it('non-admin → 403 NOT_ALLOWED on every admin route and nothing is written', async () => {
    const user = await seedLoggedIn(t, '+963944300002');
    const { mosque } = await createMosque('Al-Huda', '+963944300003');
    const as = (req: request.Test) => req.set(bearer(user.accessToken));
    const base = '/api/v1/admin/mosques';
    const attempts = [
      () =>
        as(http().post(base)).send({ name: 'X', managerPhone: '+963944300004', managerName: 'X' }),
      () => as(http().get(base)),
      () => as(http().patch(`${base}/${mosque.id}`)).send({ name: 'X' }),
      () => as(http().post(`${base}/${mosque.id}/deactivate`)),
      () => as(http().post(`${base}/${mosque.id}/reactivate`)),
      () =>
        as(http().put(`${base}/${mosque.id}/manager`)).send({
          managerPhone: '+963944300004',
          managerName: 'X',
        }),
      () => as(http().post(`${base}/${mosque.id}/manager/invite`)),
    ];
    for (const attempt of attempts) {
      const r = await attempt().expect(403);
      expect(r.body).toEqual({ error: { code: 'NOT_ALLOWED', message: expect.any(String) } });
    }
    expect(await t.prisma.account.count({ where: { phone: '+963944300004' } })).toBe(0);
    expect(await t.prisma.mosque.findUniqueOrThrow({ where: { id: mosque.id } })).toMatchObject({
      name: 'Al-Huda',
      status: 'ACTIVE',
    });
  });

  it('existing account with a password as manager → no invite, role appears', async () => {
    const existing = await seedLoggedIn(t, '+963944300005');
    const created = await createMosque('Al-Rahma', '0944300005', 'Omar Haddad');
    expect(created.invite).toBeUndefined();
    // The account had no name yet, so the admin's one fills it in.
    expect(created.mosque.managerName).toBe('Omar Haddad');
    expect(created).not.toHaveProperty('invite');
    expect(created.mosque.managerAccountId).toBe(existing.accountId);
    expect(await rolesOf(existing.accessToken)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: created.mosque.id,
        mosqueName: 'Al-Rahma',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
  });

  it('replacing the manager moves the MANAGER role; the old account is kept', async () => {
    const oldManager = await seedLoggedIn(t, '+963944300006');
    const newManager = await seedLoggedIn(t, '+963944300007', { fullName: 'Khaled Saleh' });
    const { mosque } = await createMosque('Al-Fajr', oldManager.phone);

    const r = await asAdmin
      .put(`/admin/mosques/${mosque.id}/manager`, {
        managerPhone: '00963944300007',
        managerName: 'New Manager',
      })
      .expect(200);
    // The new manager's own name stays: the admin's request never overwrites an existing name.
    expect(r.body).toEqual({
      mosque: expect.objectContaining({
        id: mosque.id,
        managerAccountId: newManager.accountId,
        managerPhone: newManager.phone,
        managerName: 'Khaled Saleh',
      }),
    });

    expect(await rolesOf(oldManager.accessToken)).toEqual([]);
    expect(await rolesOf(newManager.accessToken)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: mosque.id,
        mosqueName: 'Al-Fajr',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
    expect(await t.prisma.account.count({ where: { id: oldManager.accountId } })).toBe(1);
  });

  it('replacing the manager with a new number → invite for the new manager', async () => {
    const { mosque } = await createMosque('Al-Iman', '+963944300008');
    const r = await asAdmin
      .put(`/admin/mosques/${mosque.id}/manager`, {
        managerPhone: '944300009',
        managerName: 'New Manager',
      })
      .expect(200);
    const account = await t.prisma.account.findUniqueOrThrow({
      where: { phone: '+963944300009' },
    });
    expect(r.body.mosque.managerAccountId).toBe(account.id);
    const token = await redeem('+963944300009', r.body.invite.code as string);
    expect(await rolesOf(token)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: mosque.id,
        mosqueName: 'Al-Iman',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
  });

  it('deactivate hides the MANAGER role and blocks writes but not reads; reactivate restores', async () => {
    const manager = await seedLoggedIn(t, '+963944300010');
    const { mosque } = await createMosque('Al-Salam', manager.phone);
    const scoped = `/api/v1/test/mosques/${mosque.id}`;
    await http().post(scoped).set(bearer(manager.accessToken)).expect(200);

    const deactivated = await asAdmin.post(`/admin/mosques/${mosque.id}/deactivate`).expect(200);
    expect(deactivated.body).toMatchObject({
      id: mosque.id,
      status: 'DEACTIVATED',
      deactivatedAt: expect.any(String),
    });
    expect(await rolesOf(manager.accessToken)).toEqual([]);
    await http().get(scoped).set(bearer(manager.accessToken)).expect(200);
    const blocked = await http().post(scoped).set(bearer(manager.accessToken)).expect(409);
    expect(blocked.body.error.code).toBe('MOSQUE_DEACTIVATED');

    // Repeating the action is harmless (retries) and keeps the original timestamp.
    const again = await asAdmin.post(`/admin/mosques/${mosque.id}/deactivate`).expect(200);
    expect(again.body.deactivatedAt).toBe(deactivated.body.deactivatedAt);

    const reactivated = await asAdmin.post(`/admin/mosques/${mosque.id}/reactivate`).expect(200);
    expect(reactivated.body).toMatchObject({ status: 'ACTIVE', deactivatedAt: null });
    expect(await rolesOf(manager.accessToken)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: mosque.id,
        mosqueName: 'Al-Salam',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);
    await http().post(scoped).set(bearer(manager.accessToken)).expect(200);
  });

  it('mosque-scoped rules: other accounts 403, unknown mosque 404 MOSQUE_NOT_FOUND', async () => {
    const { mosque } = await createMosque('Al-Aqsa', '+963944300011');
    const other = await seedLoggedIn(t, '+963944300012');
    const forbidden = await http()
      .get(`/api/v1/test/mosques/${mosque.id}`)
      .set(bearer(other.accessToken))
      .expect(403);
    expect(forbidden.body.error.code).toBe('NOT_ALLOWED');
    // Platform admins do not bypass mosque-scoped rules.
    await http()
      .get(`/api/v1/test/mosques/${mosque.id}`)
      .set(bearer(admin.accessToken))
      .expect(403);
    const missing = await http()
      .get(`/api/v1/test/mosques/${UNKNOWN_ID}`)
      .set(bearer(other.accessToken))
      .expect(404);
    expect(missing.body.error.code).toBe('MOSQUE_NOT_FOUND');
  });

  it('PATCH renames (trimmed); blank or 121-char names → 400 VALIDATION_FAILED', async () => {
    const manager = await seedLoggedIn(t, '+963944300013');
    const { mosque } = await createMosque('Old Name', manager.phone);
    const r = await asAdmin
      .patch(`/admin/mosques/${mosque.id}`, { name: ' New Name ' })
      .expect(200);
    expect(r.body).toMatchObject({ id: mosque.id, name: 'New Name' });
    expect(await rolesOf(manager.accessToken)).toEqual([
      {
        role: 'MANAGER',
        mosqueId: mosque.id,
        mosqueName: 'New Name',
        activeCircleCount: 0,
        activeStudentCount: 0,
      },
    ]);

    for (const name of ['   ', 'x'.repeat(121)]) {
      const bad = await asAdmin.patch(`/admin/mosques/${mosque.id}`, { name }).expect(400);
      expect(bad.body.error.code).toBe('VALIDATION_FAILED');
    }
    await asAdmin.patch(`/admin/mosques/${mosque.id}`, { name: 'x'.repeat(120) }).expect(200);
    const blank = await asAdmin
      .post('/admin/mosques', { name: '', managerPhone: '+963944300014', managerName: 'Ahmad' })
      .expect(400);
    expect(blank.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('an empty or 121-character manager name → 400 VALIDATION_FAILED and nothing is written', async () => {
    const { mosque } = await createMosque('Al-Nour', '+963944300020');
    for (const managerName of ['  ', 'x'.repeat(121)]) {
      const created = await asAdmin
        .post('/admin/mosques', { name: 'Bad', managerPhone: '+963944300021', managerName })
        .expect(400);
      expect(created.body.error.code).toBe('VALIDATION_FAILED');
      const replaced = await asAdmin
        .put(`/admin/mosques/${mosque.id}/manager`, { managerPhone: '+963944300021', managerName })
        .expect(400);
      expect(replaced.body.error.code).toBe('VALIDATION_FAILED');
    }
    expect(await t.prisma.account.count({ where: { phone: '+963944300021' } })).toBe(0);
  });

  it('an unparseable manager phone → 400 INVALID_PHONE and nothing is written', async () => {
    const before = await t.prisma.mosque.count();
    const r = await asAdmin
      .post('/admin/mosques', { name: 'Al-Taqwa', managerPhone: '12345', managerName: 'Ahmad' })
      .expect(400);
    expect(r.body.error.code).toBe('INVALID_PHONE');
    expect(await t.prisma.mosque.count()).toBe(before);

    const { mosque } = await createMosque('Al-Taqwa', '+963944300015');
    const put = await asAdmin
      .put(`/admin/mosques/${mosque.id}/manager`, {
        managerPhone: 'not-a-phone',
        managerName: 'New Manager',
      })
      .expect(400);
    expect(put.body.error.code).toBe('INVALID_PHONE');
  });

  it('unknown mosque id → 404 MOSQUE_NOT_FOUND; malformed id → 400 VALIDATION_FAILED', async () => {
    const routes = [
      () => asAdmin.patch(`/admin/mosques/${UNKNOWN_ID}`, { name: 'X' }),
      () => asAdmin.post(`/admin/mosques/${UNKNOWN_ID}/deactivate`),
      () => asAdmin.post(`/admin/mosques/${UNKNOWN_ID}/reactivate`),
      () =>
        asAdmin.put(`/admin/mosques/${UNKNOWN_ID}/manager`, {
          managerPhone: '+963944300016',
          managerName: 'New Manager',
        }),
      () => asAdmin.post(`/admin/mosques/${UNKNOWN_ID}/manager/invite`),
    ];
    for (const route of routes) {
      const r = await route().expect(404);
      expect(r.body.error.code).toBe('MOSQUE_NOT_FOUND');
    }
    expect(await t.prisma.account.count({ where: { phone: '+963944300016' } })).toBe(0);

    const malformed = await asAdmin.post('/admin/mosques/not-a-uuid/deactivate').expect(400);
    expect(malformed.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('POST manager/invite issues a fresh invite and revokes the previous one', async () => {
    const created = await createMosque('Al-Kawthar', '+963944300017');
    const r = await asAdmin.post(`/admin/mosques/${created.mosque.id}/manager/invite`).expect(201);
    expect(r.body).toEqual({
      code: expect.any(String),
      expiresAt: expect.any(String),
      whatsappUrl: expect.stringMatching(/^https:\/\/wa\.me\/963944300017\?text=/),
      message: expect.any(String),
    });
    expect(r.body.code).not.toBe(created.invite?.code);

    const stale = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone: '+963944300017', code: created.invite?.code, password: 'manager-pass' });
    expect(stale.status).not.toBe(200);
    await redeem('+963944300017', r.body.code as string);
  });

  it('GET /admin/mosques lists every mosque, active and deactivated, oldest first', async () => {
    const a = await createMosque('List A', '+963944300018');
    const b = await createMosque('List B', '+963944300019');
    await asAdmin.post(`/admin/mosques/${b.mosque.id}/deactivate`).expect(200);

    const r = await asAdmin.get('/admin/mosques').expect(200);
    const list = r.body as { id: string; status: string }[];
    const ids = list.map((m) => m.id);
    expect(ids.indexOf(a.mosque.id)).toBeLessThan(ids.indexOf(b.mosque.id));
    expect(list.find((m) => m.id === b.mosque.id)?.status).toBe('DEACTIVATED');
    expect(list.find((m) => m.id === a.mosque.id)).toMatchObject({
      status: 'ACTIVE',
      managerPhone: '+963944300018',
      managerName: 'Ahmad Khalil',
    });
  });

  describe('managerJoined', () => {
    const joinedOf = async (id: string) => {
      const r = await asAdmin.get('/admin/mosques').expect(200);
      return (r.body as { id: string; managerJoined: boolean }[]).find((m) => m.id === id)
        ?.managerJoined;
    };

    it("a new mosque's manager has not joined", async () => {
      const created = await createMosque('Joined A', '+963944300090');
      expect(created.mosque).toMatchObject({ managerJoined: false });
      expect(await joinedOf(created.mosque.id)).toBe(false);
    });

    it('the manager has joined once they redeem', async () => {
      const created = await createMosque('Joined B', '+963944300091');
      await redeem('+963944300091', created.invite?.code ?? '');
      expect(await joinedOf(created.mosque.id)).toBe(true);
    });

    it('a manager who already had a password has joined at once', async () => {
      const created = await createMosque('Joined C', '+963944300092');
      await seedLoggedIn(t, '+963944300093');
      const r = await asAdmin
        .put(`/admin/mosques/${created.mosque.id}/manager`, {
          managerPhone: '+963944300093',
          managerName: 'Omar Haddad',
        })
        .expect(200);
      expect((r.body as { mosque: { managerJoined: boolean } }).mosque.managerJoined).toBe(true);
    });
  });
});
