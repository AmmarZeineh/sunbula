import { Controller, Get, Param } from '@nestjs/common';
import request from 'supertest';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { CurrentActor } from '../../src/shared/presentation/current-actor.decorator';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/**
 * Test-only route exercising AccessPolicy.canViewRecord against the real database, standing in
 * for recitation reads until Task 15 (its suite adds the HTTP assertions on real records).
 */
@Controller('test/students/:studentId/records/:mosqueId')
class CanViewRecordController {
  constructor(private readonly access: AccessPolicy) {}

  @Get()
  async check(
    @CurrentActor() actor: Actor,
    @Param('studentId') studentId: string,
    @Param('mosqueId') mosqueId: string,
  ): Promise<{ allowed: boolean }> {
    return { allowed: await this.access.canViewRecord(actor, { studentId, mosqueId }) };
  }
}

interface StudentBody {
  id: string;
  fullName: string;
  status: 'ACTIVE' | 'INACTIVE';
  currentCircleId: string | null;
  currentMosqueId: string;
  createdAt: string;
}

interface CreatedBody {
  student: StudentBody;
  invites: { phone: string; invite?: { code: string } }[];
}

const DAY_MS = 24 * 60 * 60 * 1000;

describe('transfers between mosques', () => {
  let t: TestApp;
  let admin: LoggedIn;
  let managerA: LoggedIn;
  let managerB: LoggedIn;
  let teacherA: LoggedIn;
  let teacherB: LoggedIn;
  let mosqueA: string;
  let mosqueB: string;
  let circleA: string;
  let circleA2: string;
  let circleB: string;
  let phoneSeq = 0;

  const http = () => request(t.app.getHttpServer());
  const as = (token: string) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(token)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(token)),
  });
  const newPhone = () => `+96394470${String(++phoneSeq).padStart(4, '0')}`;

  async function createMosque(name: string, managerPhone: string): Promise<string> {
    const r = await as(admin.accessToken)
      .post('/admin/mosques', { name, managerPhone, managerName: 'Manager' })
      .expect(201);
    return (r.body as { mosque: { id: string } }).mosque.id;
  }

  async function createCircle(by: LoggedIn, mosqueId: string, teacherPhone: string) {
    const r = await as(by.accessToken)
      .post(`/mosques/${mosqueId}/circles`, {
        name: 'Circle',
        teacherPhone,
        teacherName: 'Teacher',
        scheduleDays: [0],
      })
      .expect(201);
    return (r.body as { circle: { id: string } }).circle.id;
  }

  /** A student in circle A with one new guardian, who is logged in. */
  async function studentWithGuardian() {
    const phone = newPhone();
    const r = await as(teacherA.accessToken)
      .post(`/circles/${circleA}/students`, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [{ phone, name: 'Guardian' }],
      })
      .expect(201);
    const created = r.body as CreatedBody;
    const redeemed = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone, code: created.invites[0]?.invite?.code, password: 'guardian-pass' })
      .expect(200);
    return {
      student: created.student,
      guardianToken: (redeemed.body as { accessToken: string }).accessToken,
    };
  }

  async function createCode(token: string, studentId: string): Promise<string> {
    const r = await as(token).post(`/students/${studentId}/transfer-codes`).expect(201);
    return (r.body as { code: string }).code;
  }

  const transfer = (code: string, circleId = circleB, token = managerB.accessToken) =>
    as(token).post(`/mosques/${mosqueB}/transfers`, { code, circleId });

  async function transferred() {
    const setup = await studentWithGuardian();
    const code = await createCode(managerA.accessToken, setup.student.id);
    await transfer(code).expect(201);
    return setup;
  }

  async function canView(token: string, studentId: string, mosqueId: string): Promise<boolean> {
    const r = await as(token).get(`/test/students/${studentId}/records/${mosqueId}`).expect(200);
    return (r.body as { allowed: boolean }).allowed;
  }

  async function expectError(pending: request.Test, status: number, code: string): Promise<void> {
    const r = await pending.expect(status);
    expect(r.body.error.code).toBe(code);
  }

  beforeAll(async () => {
    t = await createTestApp({ controllers: [CanViewRecordController] });
    admin = await seedLoggedIn(t, '+963944600000', { isPlatformAdmin: true });
    managerA = await seedLoggedIn(t, '+963944600001');
    managerB = await seedLoggedIn(t, '+963944600002');
    teacherA = await seedLoggedIn(t, '+963944600003');
    teacherB = await seedLoggedIn(t, '+963944600004');
    mosqueA = await createMosque('Mosque A', managerA.phone);
    mosqueB = await createMosque('Mosque B', managerB.phone);
    circleA = await createCircle(managerA, mosqueA, teacherA.phone);
    circleA2 = await createCircle(managerA, mosqueA, teacherA.phone);
    circleB = await createCircle(managerB, mosqueB, teacherB.phone);
  });
  afterAll(async () => {
    await t.close();
  });

  it('moves the student: old enrollment ended, new one open, guardians unchanged', async () => {
    const { student, guardianToken } = await studentWithGuardian();
    const created = await as(managerA.accessToken)
      .post(`/students/${student.id}/transfer-codes`)
      .expect(201);
    expect(created.body).toEqual({ code: expect.any(String), expiresAt: expect.any(String) });
    const { code, expiresAt } = created.body as { code: string; expiresAt: string };
    expect(Math.abs(Date.parse(expiresAt) - (Date.now() + 7 * DAY_MS))).toBeLessThan(60_000);
    const stored = await t.prisma.transferCode.findMany({ where: { studentId: student.id } });
    expect(stored).toHaveLength(1);
    expect(stored[0]?.codeHash).not.toContain(code);

    const r = await transfer(code).expect(201);
    expect(r.body).toEqual({
      student: { ...student, currentMosqueId: mosqueB, currentCircleId: circleB },
    });
    const enrollments = await t.prisma.enrollment.findMany({
      where: { studentId: student.id },
      orderBy: { startedAt: 'asc' },
    });
    expect(enrollments).toEqual([
      expect.objectContaining({ mosqueId: mosqueA, circleId: circleA, endedAt: expect.any(Date) }),
      expect.objectContaining({ mosqueId: mosqueB, circleId: circleB, endedAt: null }),
    ]);
    const guardians = await t.prisma.studentGuardian.findMany({ where: { studentId: student.id } });
    expect(guardians).toEqual([expect.objectContaining({ removedAt: null })]);

    const detail = await as(guardianToken).get(`/students/${student.id}`).expect(200);
    expect(detail.body).toMatchObject({
      view: 'current',
      currentMosqueId: mosqueB,
      guardians: [expect.anything()],
    });
    const me = await as(guardianToken).get('/me').expect(200);
    expect(me.body.roles).toEqual([expect.objectContaining({ mosqueName: 'Mosque B' })]);
  });

  it('new mosque manager sees records created in the old mosque', async () => {
    const { student } = await transferred();
    expect(await canView(managerB.accessToken, student.id, mosqueA)).toBe(true);
    expect(await canView(teacherB.accessToken, student.id, mosqueA)).toBe(true);
    const detail = await as(managerB.accessToken).get(`/students/${student.id}`).expect(200);
    expect(detail.body).toMatchObject({
      view: 'current',
      currentMosqueId: mosqueB,
      guardians: expect.any(Array),
    });
    const listed = await as(managerB.accessToken).get(`/mosques/${mosqueB}/students`).expect(200);
    expect(listed.body.map((s: StudentBody) => s.id)).toContain(student.id);
  });

  it('old mosque manager still reads old records but gets 403 on records created after transfer', async () => {
    const { student } = await transferred();
    expect(await canView(managerA.accessToken, student.id, mosqueA)).toBe(true);
    expect(await canView(managerA.accessToken, student.id, mosqueB)).toBe(false);
    expect(await canView(teacherA.accessToken, student.id, mosqueA)).toBe(false);

    const history = await as(managerA.accessToken).get(`/students/${student.id}`).expect(200);
    expect(history.body).toEqual({
      view: 'history',
      id: student.id,
      fullName: 'Omar',
      status: 'ACTIVE',
    });
    await as(teacherA.accessToken).get(`/students/${student.id}`).expect(403);
    const listed = await as(managerA.accessToken).get(`/mosques/${mosqueA}/students`).expect(200);
    expect(listed.body.map((s: StudentBody) => s.id)).not.toContain(student.id);
    // The old mosque can no longer write to the student.
    await expectError(
      as(managerA.accessToken).post(`/students/${student.id}/move`, { circleId: circleA2 }),
      403,
      'NOT_ALLOWED',
    );
    await expectError(
      as(managerA.accessToken).post(`/students/${student.id}/transfer-codes`),
      403,
      'NOT_ALLOWED',
    );
  });

  it('code is single use and expires after 7 days', async () => {
    const { student } = await studentWithGuardian();
    const code = await createCode(managerA.accessToken, student.id);
    await transfer(code).expect(201);
    await expectError(transfer(code), 409, 'TRANSFER_CODE_USED');

    const second = await studentWithGuardian();
    const expiring = await createCode(managerA.accessToken, second.student.id);
    // 7 days have passed: move the stored expiry into the past.
    await t.prisma.transferCode.updateMany({
      where: { studentId: second.student.id },
      data: { expiresAt: new Date(Date.now() - 1000) },
    });
    await expectError(transfer(expiring), 409, 'TRANSFER_CODE_EXPIRED');
    const after = await t.prisma.student.findUniqueOrThrow({ where: { id: second.student.id } });
    expect(after.currentMosqueId).toBe(mosqueA);
  });

  it('a new code revokes the older one; an unknown code is 400 INVALID_TRANSFER_CODE', async () => {
    const { student } = await studentWithGuardian();
    const older = await createCode(managerA.accessToken, student.id);
    const newer = await createCode(managerA.accessToken, student.id);
    await expectError(transfer(older), 409, 'TRANSFER_CODE_REVOKED');
    await expectError(transfer('ZZZZZZZZ'), 400, 'INVALID_TRANSFER_CODE');
    await transfer(newer.toLowerCase()).expect(201);
  });

  it('target circle from a different mosque → 400 CIRCLE_NOT_IN_MOSQUE', async () => {
    const { student } = await studentWithGuardian();
    const code = await createCode(managerA.accessToken, student.id);
    await expectError(transfer(code, circleA2), 400, 'CIRCLE_NOT_IN_MOSQUE');
    const code2 = await t.prisma.transferCode.findFirstOrThrow({
      where: { studentId: student.id },
    });
    expect(code2.usedAt).toBeNull();
    await transfer(code).expect(201);
  });

  it('refuses a transfer into the current mosque with 400 SAME_MOSQUE', async () => {
    const { student } = await studentWithGuardian();
    const code = await createCode(managerA.accessToken, student.id);
    await expectError(
      as(managerA.accessToken).post(`/mosques/${mosqueA}/transfers`, { code, circleId: circleA2 }),
      400,
      'SAME_MOSQUE',
    );
  });

  it('guardian can no longer create a transfer code', async () => {
    const { student, guardianToken } = await studentWithGuardian();
    await expectError(
      as(guardianToken).post(`/students/${student.id}/transfer-codes`),
      403,
      'NOT_ALLOWED',
    );
    expect(await t.prisma.transferCode.count({ where: { studentId: student.id } })).toBe(0);
  });

  it('only the current manager creates codes, and only the target manager redeems', async () => {
    const { student, guardianToken } = await studentWithGuardian();
    for (const outsider of [teacherA, managerB, admin]) {
      await expectError(
        as(outsider.accessToken).post(`/students/${student.id}/transfer-codes`),
        403,
        'NOT_ALLOWED',
      );
    }
    const code = await createCode(managerA.accessToken, student.id);
    for (const outsider of [teacherB, managerA, admin]) {
      await expectError(transfer(code, circleB, outsider.accessToken), 403, 'NOT_ALLOWED');
    }
    await expectError(transfer(code, circleB, guardianToken), 403, 'NOT_ALLOWED');
    await transfer(code).expect(201);
  });

  it('manager creates code for inactive student; the redeem reactivates it', async () => {
    const { student, guardianToken } = await studentWithGuardian();
    await as(managerA.accessToken).post(`/students/${student.id}/deactivate`).expect(200);
    for (const outsider of [{ accessToken: guardianToken }, teacherA, managerB, admin]) {
      await expectError(
        as(outsider.accessToken).post(`/students/${student.id}/transfer-codes`),
        403,
        'NOT_ALLOWED',
      );
    }
    const code = await createCode(managerA.accessToken, student.id);
    const r = await transfer(code).expect(201);
    expect(r.body.student).toMatchObject({
      status: 'ACTIVE',
      currentMosqueId: mosqueB,
      currentCircleId: circleB,
    });
    const open = await t.prisma.enrollment.findMany({
      where: { studentId: student.id, endedAt: null },
    });
    expect(open.map((e) => e.circleId)).toEqual([circleB]);
    const revisions = await t.prisma.revision.findMany({ where: { entityId: student.id } });
    expect(revisions).toEqual([
      expect.objectContaining({
        entityType: 'STUDENT',
        editedBy: managerB.accountId,
        before: { status: 'INACTIVE', currentCircleId: null },
        after: { status: 'ACTIVE', currentCircleId: circleB },
      }),
    ]);
    await as(guardianToken).get(`/students/${student.id}`).expect(200);
  });

  it('deactivation revokes the open code: its redeem gets 409 TRANSFER_CODE_REVOKED', async () => {
    const { student } = await studentWithGuardian();
    const code = await createCode(managerA.accessToken, student.id);
    await as(managerA.accessToken).post(`/students/${student.id}/deactivate`).expect(200);
    const rows = await t.prisma.transferCode.findMany({ where: { studentId: student.id } });
    expect(rows).toEqual([
      expect.objectContaining({ revokedAt: expect.any(Date), revokedBy: managerA.accountId }),
    ]);
    await expectError(transfer(code), 409, 'TRANSFER_CODE_REVOKED');
    const stored = await t.prisma.student.findUniqueOrThrow({ where: { id: student.id } });
    expect(stored.status).toBe('INACTIVE');
  });

  /** A fresh mosque (own manager, circle, students), deactivated by the admin when asked. */
  async function mosqueWithStudents(names: string[], deactivated: boolean) {
    const manager = await seedLoggedIn(t, newPhone());
    const mosqueId = await createMosque('Mosque C', manager.phone);
    const circleId = await createCircle(manager, mosqueId, newPhone());
    const students: StudentBody[] = [];
    for (const fullName of names) {
      const r = await as(manager.accessToken)
        .post(`/circles/${circleId}/students`, {
          fullName,
          gender: 'MALE',
          guardians: [{ phone: newPhone(), name: 'Guardian' }],
        })
        .expect(201);
      students.push((r.body as CreatedBody).student);
    }
    if (deactivated) {
      await as(admin.accessToken).post(`/admin/mosques/${mosqueId}/deactivate`).expect(200);
    }
    return { manager, mosqueId, students };
  }

  it('manager of deactivated mosque gets 409 MOSQUE_DEACTIVATED', async () => {
    const { manager, students } = await mosqueWithStudents(['Omar'], true);
    const r = await as(manager.accessToken)
      .post(`/students/${students[0]?.id}/transfer-codes`)
      .expect(409);
    expect(r.body.error).toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
      message: expect.stringContaining('platform admin'),
    });
  });

  it("admin creates code only for a deactivated mosque's student", async () => {
    const { students } = await mosqueWithStudents(['Omar'], true);
    const studentId = students[0]?.id ?? '';
    const older = await as(admin.accessToken)
      .post(`/admin/students/${studentId}/transfer-codes`)
      .expect(201);
    expect(older.body).toEqual({ code: expect.any(String), expiresAt: expect.any(String) });
    const expiresAt = Date.parse((older.body as { expiresAt: string }).expiresAt);
    expect(Math.abs(expiresAt - (Date.now() + 7 * DAY_MS))).toBeLessThan(60_000);
    const newer = await as(admin.accessToken)
      .post(`/admin/students/${studentId}/transfer-codes`)
      .expect(201);
    await expectError(
      transfer((older.body as { code: string }).code),
      409,
      'TRANSFER_CODE_REVOKED',
    );
    const r = await transfer((newer.body as { code: string }).code).expect(201);
    expect(r.body.student).toMatchObject({ currentMosqueId: mosqueB, currentCircleId: circleB });
    await expectError(transfer((newer.body as { code: string }).code), 409, 'TRANSFER_CODE_USED');
  });

  it('admin on active mosque gets 409 MOSQUE_ACTIVE', async () => {
    const { student } = await studentWithGuardian();
    await expectError(
      as(admin.accessToken).post(`/admin/students/${student.id}/transfer-codes`),
      409,
      'MOSQUE_ACTIVE',
    );
    expect(await t.prisma.transferCode.count({ where: { studentId: student.id } })).toBe(0);
  });

  it("lists a mosque's students to the admin, sorted by fullName", async () => {
    const { mosqueId, manager, students } = await mosqueWithStudents(
      ['زيد', 'أحمد', 'بلال'],
      false,
    );
    const bilal = students[2]?.id ?? '';
    await as(manager.accessToken).post(`/students/${bilal}/deactivate`).expect(200);
    const r = await as(admin.accessToken).get(`/admin/mosques/${mosqueId}/students`).expect(200);
    expect(r.body).toEqual([
      { id: students[1]?.id, fullName: 'أحمد', status: 'ACTIVE' },
      { id: bilal, fullName: 'بلال', status: 'INACTIVE' },
      { id: students[0]?.id, fullName: 'زيد', status: 'ACTIVE' },
    ]);
    await expectError(
      as(admin.accessToken).get('/admin/mosques/019a4f00-0000-7000-8000-000000000000/students'),
      404,
      'MOSQUE_NOT_FOUND',
    );
  });

  it('non-admin on admin routes gets 403', async () => {
    const { manager, mosqueId, students } = await mosqueWithStudents(['Omar'], true);
    for (const actor of [manager, managerA, teacherA]) {
      await expectError(
        as(actor.accessToken).post(`/admin/students/${students[0]?.id}/transfer-codes`),
        403,
        'NOT_ALLOWED',
      );
      await expectError(
        as(actor.accessToken).get(`/admin/mosques/${mosqueId}/students`),
        403,
        'NOT_ALLOWED',
      );
    }
  });

  it('validates the body and ids', async () => {
    await expectError(transfer('ABCDEFGH', 'not-a-uuid'), 400, 'VALIDATION_FAILED');
    await expectError(
      as(managerB.accessToken).post('/students/not-a-uuid/transfer-codes'),
      400,
      'VALIDATION_FAILED',
    );
    await expectError(
      as(admin.accessToken).post('/admin/students/not-a-uuid/transfer-codes'),
      400,
      'VALIDATION_FAILED',
    );
    await expectError(
      as(admin.accessToken).get('/admin/mosques/not-a-uuid/students'),
      400,
      'VALIDATION_FAILED',
    );
  });
});

describe('transfer redeem throttling', () => {
  let t: TestApp;
  const previousLimit = process.env['AUTH_THROTTLE_LIMIT'];

  beforeAll(async () => {
    process.env['AUTH_THROTTLE_LIMIT'] = '10';
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
    process.env['AUTH_THROTTLE_LIMIT'] = previousLimit;
  });

  it('allows 10 attempts per minute per account, then → 429 TOO_MANY_REQUESTS', async () => {
    const admin = await seedLoggedIn(t, '+963944610000', { isPlatformAdmin: true });
    const manager = await seedLoggedIn(t, '+963944610001');
    const other = await seedLoggedIn(t, '+963944610002');
    const created = await request(t.app.getHttpServer())
      .post('/api/v1/admin/mosques')
      .set(bearer(admin.accessToken))
      .send({ name: 'Mosque', managerPhone: manager.phone, managerName: 'Manager' })
      .expect(201);
    const mosqueId = (created.body as { mosque: { id: string } }).mosque.id;
    const attempt = (token: string) =>
      request(t.app.getHttpServer())
        .post(`/api/v1/mosques/${mosqueId}/transfers`)
        .set(bearer(token))
        .send({ code: 'ZZZZZZZZ', circleId: '019a4f00-0000-7000-8000-000000000000' });

    for (let i = 0; i < 10; i++) await attempt(manager.accessToken).expect(400);
    const r = await attempt(manager.accessToken).expect(429);
    expect(r.body.error.code).toBe('TOO_MANY_REQUESTS');
    // Another account (from the same IP) has its own budget.
    await attempt(other.accessToken).expect(403);
  });
});
