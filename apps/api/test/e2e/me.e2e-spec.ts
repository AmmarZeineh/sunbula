import { Controller, Get } from '@nestjs/common';
import type { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createAdmin } from '../../src/cli/create-admin';
import { CircleRoleSource } from '../../src/modules/circles/application/circle-role.source';
import { PrismaCircleRepository } from '../../src/modules/circles/infrastructure/prisma-circle.repository';
import { MosqueRoleSource } from '../../src/modules/mosques/application/mosque-role.source';
import { PrismaMosqueRepository } from '../../src/modules/mosques/infrastructure/prisma-mosque.repository';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { newId } from '../../src/shared/domain/ids';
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

  describe('role summaries', () => {
    let seq = 0;
    const at = (): Date => new Date(Date.UTC(2026, 0, 1, 0, 0, seq++));

    async function seedMosque(
      managerAccountId: string,
      name: string,
      status: 'ACTIVE' | 'DEACTIVATED' = 'ACTIVE',
    ) {
      return t.prisma.mosque.create({
        data: { id: newId(), name, status, managerAccountId, createdAt: at() },
      });
    }
    async function seedCircle(
      mosqueId: string,
      teacherAccountId: string,
      name: string,
      options: { scheduleDays?: number[]; status?: 'ACTIVE' | 'ARCHIVED' } = {},
    ) {
      return t.prisma.circle.create({
        data: {
          id: newId(),
          mosqueId,
          teacherAccountId,
          name,
          scheduleDays: options.scheduleDays ?? [0, 2],
          status: options.status ?? 'ACTIVE',
          createdAt: at(),
        },
      });
    }
    async function seedStudent(
      circle: { id: string; mosqueId: string } | null,
      mosqueId: string,
      status: 'ACTIVE' | 'INACTIVE' = 'ACTIVE',
    ) {
      await t.prisma.student.create({
        data: {
          id: newId(),
          fullName: `Student ${seq}`,
          status,
          currentCircleId: circle?.id ?? null,
          currentMosqueId: mosqueId,
          createdAt: at(),
        },
      });
    }
    async function rolesOf(accessToken: string): Promise<unknown[]> {
      const r = await http().get('/api/v1/me').set(bearer(accessToken)).expect(200);
      return r.body.roles as unknown[];
    }

    it('me returns manager circle and student counts', async () => {
      const manager = await seedLoggedIn(t, '+963944200101');
      const teacher = await seedAccount(t, '+963944200102');
      const mosque = await seedMosque(manager.accountId, 'Counted');
      const empty = await seedMosque(manager.accountId, 'Empty');
      const a = await seedCircle(mosque.id, teacher.accountId, 'A');
      const b = await seedCircle(mosque.id, teacher.accountId, 'B');
      await seedStudent(a, mosque.id);
      await seedStudent(a, mosque.id);
      await seedStudent(b, mosque.id);

      expect(await rolesOf(manager.accessToken)).toEqual([
        {
          role: 'MANAGER',
          mosqueId: mosque.id,
          mosqueName: 'Counted',
          activeCircleCount: 2,
          activeStudentCount: 3,
        },
        {
          role: 'MANAGER',
          mosqueId: empty.id,
          mosqueName: 'Empty',
          activeCircleCount: 0,
          activeStudentCount: 0,
        },
      ]);
    });

    it('counts ignore archived circles and inactive students', async () => {
      const manager = await seedLoggedIn(t, '+963944200103');
      const teacher = await seedAccount(t, '+963944200104');
      const mosque = await seedMosque(manager.accountId, 'Filtered');
      const other = await seedMosque(teacher.accountId, 'Elsewhere');
      const active = await seedCircle(mosque.id, teacher.accountId, 'Active');
      await seedCircle(mosque.id, teacher.accountId, 'Archived', { status: 'ARCHIVED' });
      const elsewhere = await seedCircle(other.id, teacher.accountId, 'Elsewhere');
      await seedStudent(active, mosque.id);
      // Deactivated: keeps its last mosque, has no circle.
      await seedStudent(null, mosque.id, 'INACTIVE');
      // Another mosque's students do not count.
      await seedStudent(elsewhere, other.id);

      expect(await rolesOf(manager.accessToken)).toEqual([
        expect.objectContaining({
          mosqueId: mosque.id,
          activeCircleCount: 1,
          activeStudentCount: 1,
        }),
      ]);
    });

    it('me returns teacher schedule days', async () => {
      const manager = await seedAccount(t, '+963944200105');
      const teacher = await seedLoggedIn(t, '+963944200106');
      const mosque = await seedMosque(manager.accountId, 'Scheduled');
      const circle = await seedCircle(mosque.id, teacher.accountId, 'Weekly', {
        scheduleDays: [1, 3, 6],
      });

      expect(await rolesOf(teacher.accessToken)).toEqual([
        {
          role: 'TEACHER',
          circleId: circle.id,
          circleName: 'Weekly',
          mosqueId: mosque.id,
          mosqueName: 'Scheduled',
          scheduleDays: [1, 3, 6],
        },
      ]);
    });

    it('me does not issue a query per role entry', async () => {
      // One account holding one MANAGER and one TEACHER role; another holding three of each.
      const single = await seedLoggedIn(t, '+963944200107');
      const many = await seedLoggedIn(t, '+963944200108');
      const singleMosque = await seedMosque(single.accountId, 'Single');
      await seedStudent(await seedCircle(singleMosque.id, single.accountId, 'S'), singleMosque.id);
      for (const n of [1, 2, 3]) {
        const mosque = await seedMosque(many.accountId, `Many ${n}`);
        await seedStudent(await seedCircle(mosque.id, many.accountId, `M${n}`), mosque.id);
      }

      const statements: string[] = [];
      const counting = new PrismaClient({
        datasources: { db: { url: process.env['DATABASE_URL'] } },
        log: [{ emit: 'event', level: 'query' }],
      });
      counting.$on('query', (e) => statements.push(e.query));
      const txHost = { tx: counting } as unknown as TransactionHost<TransactionalAdapterPrisma>;
      const sources = [
        new MosqueRoleSource(new PrismaMosqueRepository(txHost)),
        new CircleRoleSource(new PrismaCircleRepository(txHost)),
      ];
      try {
        const queriesFor = async (accountId: string): Promise<number> => {
          statements.length = 0;
          const roles = await Promise.all(sources.map((s) => s.listRoles(accountId)));
          expect(roles.flat()).toHaveLength(accountId === many.accountId ? 6 : 2);
          return statements.length;
        };
        const forSingle = await queriesFor(single.accountId);
        expect(forSingle).toBeGreaterThan(0);
        expect(await queriesFor(many.accountId)).toBe(forSingle);
      } finally {
        await counting.$disconnect();
      }
    });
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
