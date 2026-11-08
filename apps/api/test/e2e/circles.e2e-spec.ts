import { Controller, Get, Param } from '@nestjs/common';
import request from 'supertest';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { CurrentActor } from '../../src/shared/presentation/current-actor.decorator';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/** Test-only route exercising AccessPolicy.assertCanTeach against the real database. */
@Controller('test/circles/:circleId/teach')
class CanTeachController {
  constructor(private readonly access: AccessPolicy) {}

  @Get()
  async check(
    @CurrentActor() actor: Actor,
    @Param('circleId') circleId: string,
  ): Promise<{ ok: true }> {
    await this.access.assertCanTeach(actor, circleId);
    return { ok: true };
  }
}

interface CircleBody {
  id: string;
  mosqueId: string;
  name: string;
  teacherAccountId: string;
  teacherPhone: string;
  teacherName: string | null;
  scheduleDays: number[];
  status: string;
  createdAt: string;
  archivedAt: string | null;
}

interface CircleWithInviteBody {
  circle: CircleBody;
  invite?: { code: string; expiresAt: string; whatsappUrl: string; message: string };
}

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

describe('circles (manager)', () => {
  let t: TestApp;
  let admin: LoggedIn;
  let managerA: LoggedIn;
  let managerB: LoggedIn;
  let teacher: LoggedIn;
  let mosqueA: { id: string; name: string };
  let mosqueB: { id: string; name: string };

  const http = () => request(t.app.getHttpServer());
  const as = (who: LoggedIn) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(who.accessToken)).send(body),
    put: (path: string, body: object) =>
      http().put(`/api/v1${path}`).set(bearer(who.accessToken)).send(body),
    patch: (path: string, body: object) =>
      http().patch(`/api/v1${path}`).set(bearer(who.accessToken)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(who.accessToken)),
  });

  async function createMosque(name: string, managerPhone: string) {
    const r = await as(admin)
      .post('/admin/mosques', { name, managerPhone, managerName: `Manager of ${name}` })
      .expect(201);
    return (r.body as { mosque: { id: string; name: string } }).mosque;
  }

  async function createCircle(
    by: LoggedIn,
    mosqueId: string,
    body: { name: string; teacherPhone: string; teacherName?: string; scheduleDays: number[] },
  ): Promise<CircleWithInviteBody> {
    const r = await as(by)
      .post(`/mosques/${mosqueId}/circles`, { teacherName: 'Teacher', ...body })
      .expect(201);
    return r.body as CircleWithInviteBody;
  }

  async function rolesOf(who: LoggedIn): Promise<unknown[]> {
    const r = await as(who).get('/me').expect(200);
    return r.body.roles as unknown[];
  }

  beforeAll(async () => {
    t = await createTestApp({ controllers: [CanTeachController] });
    admin = await seedLoggedIn(t, '+963944400000', { isPlatformAdmin: true });
    managerA = await seedLoggedIn(t, '+963944400001');
    managerB = await seedLoggedIn(t, '+963944400002');
    teacher = await seedLoggedIn(t, '+963944400003');
    mosqueA = await createMosque('Mosque A', managerA.phone);
    mosqueB = await createMosque('Mosque B', managerB.phone);
  });
  afterAll(async () => {
    await t.close();
  });

  it('creates a circle with a new teacher number and returns their invite', async () => {
    const body = await createCircle(managerA, mosqueA.id, {
      name: ' Juz Amma ',
      teacherPhone: '0944 400 010',
      teacherName: ' Bilal Haddad ',
      scheduleDays: [4, 0, 2],
    });
    expect(body.circle).toMatchObject({
      mosqueId: mosqueA.id,
      name: 'Juz Amma',
      teacherPhone: '+963944400010',
      teacherName: 'Bilal Haddad',
      scheduleDays: [0, 2, 4],
      status: 'ACTIVE',
      archivedAt: null,
    });
    expect(body.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944400010\?/);
    const account = await t.prisma.account.findUnique({ where: { phone: '+963944400010' } });
    expect(body.circle.teacherAccountId).toBe(account?.id);
  });

  it('forbids the manager of mosque A from creating a circle in mosque B (403)', async () => {
    const r = await as(managerA)
      .post(`/mosques/${mosqueB.id}/circles`, {
        name: 'Intruder',
        teacherPhone: teacher.phone,
        teacherName: 'Teacher',
        scheduleDays: [1],
      })
      .expect(403);
    expect(r.body.error.code).toBe('NOT_ALLOWED');
    expect(await t.prisma.circle.count({ where: { mosqueId: mosqueB.id } })).toBe(0);
  });

  it('does not let a platform admin bypass the manager rule', async () => {
    await as(admin).get(`/mosques/${mosqueA.id}/circles`).expect(403);
  });

  it('answers 404 MOSQUE_NOT_FOUND and CIRCLE_NOT_FOUND for unknown ids', async () => {
    const m = await as(managerA).get(`/mosques/${UNKNOWN_ID}/circles`).expect(404);
    expect(m.body.error.code).toBe('MOSQUE_NOT_FOUND');
    const c = await as(managerA).patch(`/circles/${UNKNOWN_ID}`, { name: 'X' }).expect(404);
    expect(c.body.error.code).toBe('CIRCLE_NOT_FOUND');
  });

  it.each([[[7]], [[]], [[1, 1]], [[-1]], [[2.5]]])(
    'rejects scheduleDays %j with 400',
    async (scheduleDays) => {
      const r = await as(managerA)
        .post(`/mosques/${mosqueA.id}/circles`, {
          name: 'Bad schedule',
          teacherPhone: teacher.phone,
          teacherName: 'Teacher',
          scheduleDays,
        })
        .expect(400);
      expect(r.body.error.code).toBe('VALIDATION_FAILED');
    },
  );

  it('rejects an empty name and an invalid phone', async () => {
    await as(managerA)
      .post(`/mosques/${mosqueA.id}/circles`, {
        name: '   ',
        teacherPhone: teacher.phone,
        teacherName: 'Teacher',
        scheduleDays: [1],
      })
      .expect(400);
    const r = await as(managerA)
      .post(`/mosques/${mosqueA.id}/circles`, {
        name: 'Bad phone',
        teacherPhone: '12345',
        teacherName: 'Teacher',
        scheduleDays: [1],
      })
      .expect(400);
    expect(r.body.error.code).toBe('INVALID_PHONE');
  });

  it('rejects an empty or 121-character teacher name with 400 and writes nothing', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'Name check',
      teacherPhone: managerA.phone,
      scheduleDays: [1],
    });
    for (const teacherName of ['  ', 'x'.repeat(121)]) {
      const created = await as(managerA)
        .post(`/mosques/${mosqueA.id}/circles`, {
          name: 'Bad name',
          teacherPhone: '+963944400090',
          teacherName,
          scheduleDays: [1],
        })
        .expect(400);
      expect(created.body.error.code).toBe('VALIDATION_FAILED');
      const assigned = await as(managerA)
        .put(`/circles/${circle.id}/teacher`, { teacherPhone: '+963944400090', teacherName })
        .expect(400);
      expect(assigned.body.error.code).toBe('VALIDATION_FAILED');
    }
    expect(await t.prisma.account.count({ where: { phone: '+963944400090' } })).toBe(0);
  });

  it('lets a manager teach their own circle: /me shows MANAGER and TEACHER', async () => {
    const body = await createCircle(managerB, mosqueB.id, {
      name: 'Manager circle',
      teacherPhone: managerB.phone,
      teacherName: 'Another Name',
      scheduleDays: [6],
    });
    expect(body).not.toHaveProperty('invite');
    expect(body.circle.teacherAccountId).toBe(managerB.accountId);
    // The name the admin gave the manager stays: a request never overwrites an existing name.
    expect(body.circle).toMatchObject({
      teacherPhone: managerB.phone,
      teacherName: 'Manager of Mosque B',
    });
    const roles = await rolesOf(managerB);
    expect(roles).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ role: 'MANAGER', mosqueId: mosqueB.id, mosqueName: 'Mosque B' }),
        {
          role: 'TEACHER',
          circleId: body.circle.id,
          circleName: 'Manager circle',
          mosqueId: mosqueB.id,
          mosqueName: 'Mosque B',
          scheduleDays: [6],
        },
      ]),
    );
    expect(roles).toHaveLength(2);
  });

  it('moves the TEACHER role when the circle teacher changes', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'Moving',
      teacherPhone: managerA.phone,
      scheduleDays: [1, 3],
    });
    const teacherRole = {
      role: 'TEACHER',
      circleId: circle.id,
      circleName: 'Moving',
      mosqueId: mosqueA.id,
      mosqueName: 'Mosque A',
      scheduleDays: [1, 3],
    };
    expect(await rolesOf(managerA)).toContainEqual(teacherRole);

    const r = await as(managerA)
      .put(`/circles/${circle.id}/teacher`, {
        teacherPhone: '0944 400 003',
        teacherName: 'Yusuf Nasser',
      })
      .expect(200);
    // The seeded teacher had no name, so the one supplied fills it in.
    expect(r.body).toEqual({
      circle: expect.objectContaining({
        teacherAccountId: teacher.accountId,
        teacherPhone: teacher.phone,
        teacherName: 'Yusuf Nasser',
      }),
    });
    expect(await rolesOf(managerA)).not.toContainEqual(teacherRole);
    expect(await rolesOf(teacher)).toContainEqual(teacherRole);
  });

  it('assertCanTeach admits the teacher and the manager, but not other managers', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'Teach check',
      teacherPhone: teacher.phone,
      scheduleDays: [2],
    });
    await as(teacher).get(`/test/circles/${circle.id}/teach`).expect(200);
    await as(managerA).get(`/test/circles/${circle.id}/teach`).expect(200);
    await as(managerB).get(`/test/circles/${circle.id}/teach`).expect(403);
    await as(admin).get(`/test/circles/${circle.id}/teach`).expect(403);
    const missing = await as(teacher).get(`/test/circles/not-a-uuid/teach`).expect(404);
    expect(missing.body.error.code).toBe('CIRCLE_NOT_FOUND');
  });

  it('renames and reschedules; validates scheduleDays on PATCH', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'Patch me',
      teacherPhone: teacher.phone,
      scheduleDays: [2],
    });
    const r = await as(managerA)
      .patch(`/circles/${circle.id}`, { name: 'Patched', scheduleDays: [5, 1] })
      .expect(200);
    expect(r.body).toMatchObject({ name: 'Patched', scheduleDays: [1, 5] });
    await as(managerA)
      .patch(`/circles/${circle.id}`, { scheduleDays: [7] })
      .expect(400);
    await as(managerB).patch(`/circles/${circle.id}`, { name: 'Nope' }).expect(403);
  });

  it('reissues the teacher invite', async () => {
    const { circle, invite } = await createCircle(managerA, mosqueA.id, {
      name: 'Invite again',
      teacherPhone: '+963944400020',
      scheduleDays: [0],
    });
    const r = await as(managerA).post(`/circles/${circle.id}/teacher/invite`).expect(201);
    expect(r.body.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944400020\?/);
    expect(r.body.code).not.toBe(invite?.code);
    await as(managerB).post(`/circles/${circle.id}/teacher/invite`).expect(403);
  });

  it('never resets a teacher with a password: the admin route is the only reset', async () => {
    const confined = await seedLoggedIn(t, '+963944400040');
    const own = await createCircle(managerA, mosqueA.id, {
      name: 'Confined teacher',
      teacherPhone: confined.phone,
      scheduleDays: [2],
    });
    const takeover = await as(managerA)
      .post(`/circles/${own.circle.id}/teacher/invite`)
      .expect(409);
    expect(takeover.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
    expect(await t.prisma.invite.count({ where: { accountId: confined.accountId } })).toBe(0);
    await http()
      .post('/api/v1/auth/login')
      .send({ phone: confined.phone, password: confined.password })
      .expect(200);

    const twoMosques = await seedLoggedIn(t, '+963944400041');
    const here = await createCircle(managerA, mosqueA.id, {
      name: 'Shared teacher A',
      teacherPhone: twoMosques.phone,
      scheduleDays: [2],
    });
    await createCircle(managerB, mosqueB.id, {
      name: 'Shared teacher B',
      teacherPhone: twoMosques.phone,
      scheduleDays: [2],
    });
    const refused = await as(managerA)
      .post(`/circles/${here.circle.id}/teacher/invite`)
      .expect(409);
    expect(refused.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');

    const adminCircle = await createCircle(managerA, mosqueA.id, {
      name: 'Admin teaches',
      teacherPhone: admin.phone,
      scheduleDays: [2],
    });
    const adminRefused = await as(managerA)
      .post(`/circles/${adminCircle.circle.id}/teacher/invite`)
      .expect(409);
    expect(adminRefused.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
    expect(await t.prisma.invite.count({ where: { accountId: admin.accountId } })).toBe(0);
    await http()
      .post('/api/v1/auth/login')
      .send({ phone: admin.phone, password: admin.password })
      .expect(200);
  });

  it('withholds the code for an unredeemed manager of another mosque; their own code still works', async () => {
    const pendingPhone = '+963944400060';
    const created = await as(admin)
      .post('/admin/mosques', {
        name: 'Pending mosque',
        managerPhone: pendingPhone,
        managerName: 'Pending',
      })
      .expect(201);
    const originalCode = created.body.invite.code as string;

    const viaCreate = await createCircle(managerA, mosqueA.id, {
      name: 'Pending teacher',
      teacherPhone: pendingPhone,
      scheduleDays: [5],
    });
    expect(viaCreate).toEqual({ circle: expect.any(Object), inviteWithheld: true });

    const other = await createCircle(managerA, mosqueA.id, {
      name: 'Reassigned',
      teacherPhone: teacher.phone,
      scheduleDays: [5],
    });
    const viaAssign = await as(managerA)
      .put(`/circles/${other.circle.id}/teacher`, {
        teacherPhone: pendingPhone,
        teacherName: 'Teacher',
      })
      .expect(200);
    expect(viaAssign.body).toEqual({ circle: expect.any(Object), inviteWithheld: true });

    const viaReissue = await as(managerA)
      .post(`/circles/${viaCreate.circle.id}/teacher/invite`)
      .expect(201);
    expect(viaReissue.body).toEqual({ inviteWithheld: true });

    await http()
      .post('/api/v1/auth/redeem')
      .send({ phone: pendingPhone, code: originalCode, password: 'pending-pass' })
      .expect(200);
  });

  it('refuses to archive a circle with active students (409 CIRCLE_HAS_STUDENTS)', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'Occupied',
      teacherPhone: teacher.phone,
      scheduleDays: [4],
    });
    const created = await as(managerA)
      .post(`/circles/${circle.id}/students`, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [{ phone: '+963944400050', name: 'Guardian' }],
      })
      .expect(201);
    const r = await as(managerA).post(`/circles/${circle.id}/archive`).expect(409);
    expect(r.body.error.code).toBe('CIRCLE_HAS_STUDENTS');

    await as(managerA).post(`/students/${created.body.student.id}/deactivate`).expect(200);
    await as(managerA).post(`/circles/${circle.id}/archive`).expect(200);
  });

  it('archives idempotently; archived circles leave the list and lose the TEACHER role', async () => {
    const { circle } = await createCircle(managerA, mosqueA.id, {
      name: 'To archive',
      teacherPhone: teacher.phone,
      scheduleDays: [3],
    });
    const first = await as(managerA).post(`/circles/${circle.id}/archive`).expect(200);
    expect(first.body).toMatchObject({
      status: 'ARCHIVED',
      archivedAt: expect.any(String),
      teacherPhone: teacher.phone,
    });
    const second = await as(managerA).post(`/circles/${circle.id}/archive`).expect(200);
    expect(second.body.archivedAt).toBe(first.body.archivedAt);

    const active = await as(managerA).get(`/mosques/${mosqueA.id}/circles`).expect(200);
    expect((active.body as CircleBody[]).map((c) => c.id)).not.toContain(circle.id);
    const all = await as(managerA)
      .get(`/mosques/${mosqueA.id}/circles?includeArchived=true`)
      .expect(200);
    expect((all.body as CircleBody[]).find((c) => c.id === circle.id)).toMatchObject({
      teacherAccountId: teacher.accountId,
      teacherPhone: teacher.phone,
      teacherName: first.body.teacherName,
    });

    expect(await rolesOf(teacher)).not.toContainEqual(
      expect.objectContaining({ circleId: circle.id }),
    );
    const blocked = await as(managerA).patch(`/circles/${circle.id}`, { name: 'X' }).expect(409);
    expect(blocked.body.error.code).toBe('CIRCLE_ARCHIVED');
    const teach = await as(teacher).get(`/test/circles/${circle.id}/teach`).expect(409);
    expect(teach.body.error.code).toBe('CIRCLE_ARCHIVED');
  });

  it('refuses writes on circles of a deactivated mosque with 409, but still lists them', async () => {
    const manager = await seedLoggedIn(t, '+963944400030');
    const mosque = await createMosque('Closing', manager.phone);
    const { circle } = await createCircle(manager, mosque.id, {
      name: 'Closing circle',
      teacherPhone: teacher.phone,
      scheduleDays: [1],
    });
    await as(admin).post(`/admin/mosques/${mosque.id}/deactivate`).expect(200);

    const writes = [
      () =>
        as(manager).post(`/mosques/${mosque.id}/circles`, {
          name: 'New',
          teacherPhone: teacher.phone,
          teacherName: 'Teacher',
          scheduleDays: [1],
        }),
      () => as(manager).patch(`/circles/${circle.id}`, { name: 'Renamed' }),
      () =>
        as(manager).put(`/circles/${circle.id}/teacher`, {
          teacherPhone: manager.phone,
          teacherName: 'Teacher',
        }),
      () => as(manager).post(`/circles/${circle.id}/archive`),
      () => as(manager).post(`/circles/${circle.id}/teacher/invite`),
    ];
    for (const write of writes) {
      const r = await write().expect(409);
      expect(r.body.error.code).toBe('MOSQUE_DEACTIVATED');
    }
    const list = await as(manager).get(`/mosques/${mosque.id}/circles`).expect(200);
    expect(list.body).toEqual([expect.objectContaining({ id: circle.id, name: 'Closing circle' })]);
    expect(await rolesOf(teacher)).not.toContainEqual(
      expect.objectContaining({ circleId: circle.id }),
    );
  });
});
