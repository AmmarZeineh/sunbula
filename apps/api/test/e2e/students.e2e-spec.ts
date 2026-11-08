import { Controller, Get, Param } from '@nestjs/common';
import request from 'supertest';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { newId } from '../../src/shared/domain/ids';
import { CurrentActor } from '../../src/shared/presentation/current-actor.decorator';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

/** Test-only route exercising AccessPolicy.canViewRecord against the real database. */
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

interface InviteBody {
  code: string;
  expiresAt: string;
  whatsappUrl: string;
  message: string;
}

interface CreatedBody {
  student: StudentBody;
  invites: { phone: string; invite?: InviteBody }[];
}

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

describe('students and guardians', () => {
  let t: TestApp;
  let admin: LoggedIn;
  let managerA: LoggedIn;
  let managerB: LoggedIn;
  let teacherA1: LoggedIn;
  let teacherA2: LoggedIn;
  let teacherB1: LoggedIn;
  let mosqueA: string;
  let mosqueB: string;
  let circleA1: string;
  let circleA2: string;
  let circleB1: string;
  let phoneSeq = 0;

  const http = () => request(t.app.getHttpServer());
  const as = (token: string) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(token)).send(body),
    patch: (path: string, body: object) =>
      http().patch(`/api/v1${path}`).set(bearer(token)).send(body),
    delete: (path: string) => http().delete(`/api/v1${path}`).set(bearer(token)),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(token)),
  });

  /** Names guardian numbers 'Guardian 1', 'Guardian 2', ... in order. */
  const named = (phones: string[]) =>
    phones.map((phone, i) => ({ phone, name: `Guardian ${i + 1}` }));

  /** A fresh guardian number, never used before in this file. */
  const newPhone = () => `+96394460${String(++phoneSeq).padStart(4, '0')}`;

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

  async function addStudent(
    by: LoggedIn,
    circleId: string,
    guardianPhones: string[] = [newPhone()],
    fullName = 'Omar',
  ): Promise<CreatedBody> {
    const r = await as(by.accessToken)
      .post(`/circles/${circleId}/students`, {
        fullName,
        gender: 'MALE',
        guardians: named(guardianPhones),
      })
      .expect(201);
    return r.body as CreatedBody;
  }

  /** Redeems a guardian invite and returns the guardian's access token. */
  async function redeem(phone: string, invite: InviteBody | undefined): Promise<string> {
    const r = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone, code: invite?.code ?? '', password: 'guardian-pass' })
      .expect(200);
    return (r.body as { accessToken: string }).accessToken;
  }

  /** Adds a student with one new guardian and logs that guardian in. */
  async function studentWithGuardian(circleId = circleA1, by = teacherA1) {
    const phone = newPhone();
    const created = await addStudent(by, circleId, [phone]);
    const token = await redeem(phone, created.invites[0]?.invite);
    return { student: created.student, guardianToken: token, guardianPhone: phone };
  }

  async function accountIdOf(phone: string): Promise<string> {
    return (await t.prisma.account.findUniqueOrThrow({ where: { phone } })).id;
  }

  beforeAll(async () => {
    t = await createTestApp({ controllers: [CanViewRecordController] });
    admin = await seedLoggedIn(t, '+963944500000', { isPlatformAdmin: true });
    managerA = await seedLoggedIn(t, '+963944500001');
    managerB = await seedLoggedIn(t, '+963944500002');
    teacherA1 = await seedLoggedIn(t, '+963944500003');
    teacherA2 = await seedLoggedIn(t, '+963944500004');
    teacherB1 = await seedLoggedIn(t, '+963944500005');
    mosqueA = await createMosque('Mosque A', managerA.phone);
    mosqueB = await createMosque('Mosque B', managerB.phone);
    circleA1 = await createCircle(managerA, mosqueA, teacherA1.phone);
    circleA2 = await createCircle(managerA, mosqueA, teacherA2.phone);
    circleB1 = await createCircle(managerB, mosqueB, teacherB1.phone);
  });
  afterAll(async () => {
    await t.close();
  });

  it('teacher adds student with two guardians; both get GUARDIAN role after redeem', async () => {
    const mother = '0944 510 001';
    const father = '+963 944 510 002';
    const created = await addStudent(teacherA1, circleA1, [mother, father], '  Omar Ali  ');

    expect(created.student).toEqual({
      id: expect.any(String),
      fullName: 'Omar Ali',
      gender: 'MALE',
      status: 'ACTIVE',
      currentCircleId: circleA1,
      currentMosqueId: mosqueA,
      createdAt: expect.any(String),
    });
    expect(created.invites.map((i) => i.phone)).toEqual(['+963944510001', '+963944510002']);
    for (const entry of created.invites) {
      expect(entry.invite?.whatsappUrl).toContain(`https://wa.me/${entry.phone.slice(1)}?`);
    }
    const enrollments = await t.prisma.enrollment.findMany({
      where: { studentId: created.student.id },
    });
    expect(enrollments).toEqual([
      expect.objectContaining({ circleId: circleA1, mosqueId: mosqueA, endedAt: null }),
    ]);

    for (const [i, phone] of [mother, father].entries()) {
      const token = await redeem(phone, created.invites[i]?.invite);
      const me = await as(token).get('/me').expect(200);
      expect(me.body.roles).toEqual([
        {
          role: 'GUARDIAN',
          studentId: created.student.id,
          studentName: 'Omar Ali',
          mosqueName: 'Mosque A',
        },
      ]);
      const detail = await as(token).get(`/students/${created.student.id}`).expect(200);
      expect(detail.body.view).toBe('current');
      expect(detail.body.guardians).toEqual([
        {
          accountId: await accountIdOf('+963944510001'),
          phone: '+963944510001',
          name: 'Guardian 1',
          addedAt: expect.any(String),
        },
        {
          accountId: await accountIdOf('+963944510002'),
          phone: '+963944510002',
          name: 'Guardian 2',
          addedAt: expect.any(String),
        },
      ]);
    }
  });

  it('create requires gender', async () => {
    const guardians = named([newPhone()]);
    for (const gender of [undefined, null, 'BOY']) {
      const r = await as(teacherA1.accessToken)
        .post(`/circles/${circleA1}/students`, { fullName: 'No Gender', gender, guardians })
        .expect(400);
      expect(r.body.error.code).toBe('VALIDATION_FAILED');
    }
    const r = await as(teacherA1.accessToken)
      .post(`/circles/${circleA1}/students`, { fullName: 'Maryam', gender: 'FEMALE', guardians })
      .expect(201);
    expect(r.body.student.gender).toBe('FEMALE');
    expect(await t.prisma.student.count({ where: { fullName: 'No Gender' } })).toBe(0);
  });

  it('shows gender null for a student created before genders were recorded', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    await t.prisma.student.update({ where: { id: student.id }, data: { gender: null } });
    const r = await as(teacherA1.accessToken).get(`/students/${student.id}`).expect(200);
    expect(r.body.gender).toBeNull();
  });

  it('gives an existing account with a password the GUARDIAN role without an invite', async () => {
    const { student } = await addStudent(teacherA1, circleA1, [teacherB1.phone]);
    const created = await t.prisma.studentGuardian.findMany({ where: { studentId: student.id } });
    expect(created).toHaveLength(1);
    const me = await as(teacherB1.accessToken).get('/me').expect(200);
    expect(me.body.roles).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ role: 'GUARDIAN', studentId: student.id }),
      ]),
    );
  });

  describe('create with an idempotencyKey (a retried request)', () => {
    let keySeq = 0;
    const newKey = () => `019a5200-0000-7000-8000-${String(++keySeq).padStart(12, '0')}`;
    const create = (circleId: string, body: object, by = teacherA1) =>
      as(by.accessToken).post(`/circles/${circleId}/students`, { gender: 'MALE', ...body });

    it('creates once: the retry answers 200 with the first student and keeps its codes valid', async () => {
      const phone = newPhone();
      const body = { fullName: 'Retried', guardians: named([phone]), idempotencyKey: newKey() };
      const first = await create(circleA1, body).expect(201);
      const retry = await create(circleA1, {
        ...body,
        guardians: [{ phone: phone.replace('+963', '0'), name: 'Guardian 1' }],
      }).expect(200);

      expect(first.body).toMatchObject({ replayed: false, invites: [{ phone }] });
      expect(retry.body).toEqual({
        replayed: true,
        student: first.body.student,
        invites: [{ phone }],
      });
      expect(await t.prisma.student.count({ where: { fullName: 'Retried' } })).toBe(1);
      // The first response's code still works: the retry revoked nothing.
      await redeem(phone, (first.body as CreatedBody).invites[0]?.invite);
    });

    it('serializes a double tap: one 201 and one 200, one student', async () => {
      const body = { fullName: 'Double', guardians: named([newPhone()]), idempotencyKey: newKey() };
      const statuses = (await Promise.all([create(circleA1, body), create(circleA1, body)]))
        .map((r) => r.status)
        .sort();
      expect(statuses).toEqual([200, 201]);
      expect(await t.prisma.student.count({ where: { fullName: 'Double' } })).toBe(1);
    });

    it('refuses the key with another body or circle → 409 IDEMPOTENCY_KEY_REUSED', async () => {
      const key = newKey();
      const guardians = named([newPhone()]);
      await create(circleA1, { fullName: 'Keyed', guardians, idempotencyKey: key }).expect(201);
      const other = await create(circleA1, { fullName: 'Other', guardians, idempotencyKey: key });
      expect([other.status, other.body.error?.code]).toEqual([409, 'IDEMPOTENCY_KEY_REUSED']);
      const girl = await create(circleA1, {
        fullName: 'Keyed',
        gender: 'FEMALE',
        guardians,
        idempotencyKey: key,
      });
      expect([girl.status, girl.body.error?.code]).toEqual([409, 'IDEMPOTENCY_KEY_REUSED']);
      const moved = await create(
        circleA2,
        { fullName: 'Keyed', guardians, idempotencyKey: key },
        managerA,
      );
      expect([moved.status, moved.body.error?.code]).toEqual([409, 'IDEMPOTENCY_KEY_REUSED']);
      expect(await t.prisma.student.count({ where: { fullName: 'Other' } })).toBe(0);
    });

    it('lets exactly one of two circles win a raced key', async () => {
      const key = newKey();
      const guardians = named([newPhone()]);
      const body = { fullName: 'Raced', guardians, idempotencyKey: key };
      const results = await Promise.all([
        create(circleA1, body, managerA),
        create(circleA2, body, managerA),
      ]);
      expect(results.map((r) => r.status).sort()).toEqual([201, 409]);
      expect(results.find((r) => r.status === 409)?.body.error.code).toBe('IDEMPOTENCY_KEY_REUSED');
      expect(await t.prisma.student.count({ where: { fullName: 'Raced' } })).toBe(1);
    });

    it("answers a late retry only to who still sees the student's current placement", async () => {
      const body = { fullName: 'Moved', guardians: named([newPhone()]), idempotencyKey: newKey() };
      const first = await create(circleA1, body).expect(201);
      const id = (first.body as CreatedBody).student.id;
      await as(managerA.accessToken)
        .post(`/students/${id}/move`, { circleId: circleA2 })
        .expect(200);
      const late = await create(circleA1, body).expect(403);
      expect(late.body.error.code).toBe('NOT_ALLOWED');
      const byManager = await create(circleA1, body, managerA).expect(200);
      expect(byManager.body.student).toMatchObject({ id, currentCircleId: circleA2 });
    });

    it('rejects a malformed key → 400 VALIDATION_FAILED', async () => {
      const r = await create(circleA1, {
        fullName: 'Bad',
        guardians: named([newPhone()]),
        idempotencyKey: 'not-a-uuid',
      }).expect(400);
      expect(r.body.error.code).toBe('VALIDATION_FAILED');
    });
  });

  it('attaches one new guardian number to two students created at the same time', async () => {
    const phone = newPhone();
    const results = await Promise.all([
      as(teacherA1.accessToken).post(`/circles/${circleA1}/students`, {
        fullName: 'Twin 1',
        gender: 'MALE',
        guardians: named([phone]),
      }),
      as(teacherA2.accessToken).post(`/circles/${circleA2}/students`, {
        fullName: 'Twin 2',
        gender: 'MALE',
        guardians: named([phone]),
      }),
    ]);
    expect(results.map((r) => r.status)).toEqual([201, 201]);
    expect(await t.prisma.account.count({ where: { phone } })).toBe(1);
    const accountId = await accountIdOf(phone);
    expect(await t.prisma.studentGuardian.count({ where: { accountId, removedAt: null } })).toBe(2);
  });

  it('teacher of circle X cannot add student to circle Y', async () => {
    const before = await t.prisma.student.count();
    for (const circleId of [circleA2, circleB1]) {
      const r = await as(teacherA1.accessToken)
        .post(`/circles/${circleId}/students`, {
          fullName: 'Intruder',
          gender: 'MALE',
          guardians: named(['+963944519999']),
        })
        .expect(403);
      expect(r.body.error.code).toBe('NOT_ALLOWED');
    }
    expect(await t.prisma.student.count()).toBe(before);
    expect(await t.prisma.account.count({ where: { phone: '+963944519999' } })).toBe(0);
  });

  it('collapses duplicate guardian numbers and validates the list', async () => {
    const created = await addStudent(teacherA1, circleA1, [
      '0944 520 001',
      '+963944520001',
      '00963944520001',
    ]);
    expect(created.invites).toHaveLength(1);

    const post = (guardianPhones: string[]) =>
      as(teacherA1.accessToken).post(`/circles/${circleA1}/students`, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: named(guardianPhones),
      });
    expect((await post([]).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
    const five = [1, 2, 3, 4, 5].map((n) => `+96394452010${n}`);
    expect((await post(five).expect(400)).body.error.code).toBe('TOO_MANY_GUARDIANS');
    expect((await post(['12345']).expect(400)).body.error.code).toBe('INVALID_PHONE');
    const blank = await as(teacherA1.accessToken)
      .post(`/circles/${circleA1}/students`, {
        fullName: '   ',
        gender: 'MALE',
        guardians: named([newPhone()]),
      })
      .expect(400);
    expect(blank.body.error.code).toBe('VALIDATION_FAILED');
  });

  describe('guardian names', () => {
    const nameOf = async (phone: string) =>
      (await t.prisma.account.findUniqueOrThrow({ where: { phone } })).fullName;

    it('names a new account; another actor never overwrites it; a missing name is filled', async () => {
      const phone = newPhone();
      await as(teacherA1.accessToken)
        .post(`/circles/${circleA1}/students`, {
          fullName: 'Omar',
          gender: 'MALE',
          guardians: [{ phone, name: ' Fatima Saleh ' }],
        })
        .expect(201);
      expect(await nameOf(phone)).toBe('Fatima Saleh');

      // Another mosque's teacher, and an add-guardian call, both bring another name.
      await as(teacherB1.accessToken)
        .post(`/circles/${circleB1}/students`, {
          fullName: 'Ali',
          gender: 'MALE',
          guardians: [{ phone, name: 'Someone Else' }],
        })
        .expect(201);
      const { student } = await addStudent(teacherA1, circleA1);
      await as(teacherA1.accessToken)
        .post(`/students/${student.id}/guardians`, { phone, name: 'Third Name' })
        .expect(201);
      expect(await nameOf(phone)).toBe('Fatima Saleh');

      const unnamed = await seedLoggedIn(t, newPhone());
      await as(teacherA1.accessToken)
        .post(`/students/${student.id}/guardians`, { phone: unnamed.phone, name: 'Huda Saleh' })
        .expect(201);
      expect(await nameOf(unnamed.phone)).toBe('Huda Saleh');
      const detail = await as(teacherA1.accessToken).get(`/students/${student.id}`).expect(200);
      expect(detail.body.guardians.map((g: { name: string | null }) => g.name)).toEqual([
        'Guardian 1',
        'Fatima Saleh',
        'Huda Saleh',
      ]);
    });

    it('the same number twice keeps the first name', async () => {
      const phone = newPhone();
      await as(teacherA1.accessToken)
        .post(`/circles/${circleA1}/students`, {
          fullName: 'Omar',
          gender: 'MALE',
          guardians: [
            { phone, name: 'First Name' },
            { phone: phone.replace('+963', '0'), name: 'Second Name' },
          ],
        })
        .expect(201);
      expect(await nameOf(phone)).toBe('First Name');
    });

    it.each([
      ['empty', '  '],
      ['121 characters', 'x'.repeat(121)],
    ])('rejects a %s guardian name with 400 and writes nothing', async (_label, name) => {
      const phone = newPhone();
      const created = await as(teacherA1.accessToken)
        .post(`/circles/${circleA1}/students`, {
          fullName: 'Omar',
          gender: 'MALE',
          guardians: [{ phone, name }],
        })
        .expect(400);
      expect(created.body.error.code).toBe('VALIDATION_FAILED');
      const { student } = await addStudent(teacherA1, circleA1);
      const added = await as(teacherA1.accessToken)
        .post(`/students/${student.id}/guardians`, { phone, name })
        .expect(400);
      expect(added.body.error.code).toBe('VALIDATION_FAILED');
      expect(await t.prisma.account.count({ where: { phone } })).toBe(0);
    });
  });

  it('guardian of child A cannot GET child B', async () => {
    const a = await studentWithGuardian();
    const b = await studentWithGuardian();
    await as(a.guardianToken).get(`/students/${a.student.id}`).expect(200);
    const r = await as(a.guardianToken).get(`/students/${b.student.id}`).expect(403);
    expect(r.body.error.code).toBe('NOT_ALLOWED');
  });

  it('teacher in mosque A cannot GET a student in mosque B', async () => {
    const { student } = await addStudent(teacherB1, circleB1);
    await as(teacherB1.accessToken).get(`/students/${student.id}`).expect(200);
    await as(managerB.accessToken).get(`/students/${student.id}`).expect(200);
    for (const outsider of [teacherA1, managerA, admin]) {
      const r = await as(outsider.accessToken).get(`/students/${student.id}`).expect(403);
      expect(r.body.error.code).toBe('NOT_ALLOWED');
    }
  });

  it('answers 404 STUDENT_NOT_FOUND for an unknown id and 400 for a malformed one', async () => {
    const r = await as(managerA.accessToken).get(`/students/${UNKNOWN_ID}`).expect(404);
    expect(r.body.error.code).toBe('STUDENT_NOT_FOUND');
    await as(managerA.accessToken).get('/students/not-a-uuid').expect(400);
  });

  it('move to a circle in another mosque → 400 CIRCLE_NOT_IN_MOSQUE', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    const r = await as(managerA.accessToken)
      .post(`/students/${student.id}/move`, { circleId: circleB1 })
      .expect(400);
    expect(r.body.error.code).toBe('CIRCLE_NOT_IN_MOSQUE');
    const row = await t.prisma.student.findUniqueOrThrow({ where: { id: student.id } });
    expect(row.currentCircleId).toBe(circleA1);
  });

  it('after move, old teacher gets 403 and new teacher 200', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    await as(teacherA1.accessToken)
      .post(`/students/${student.id}/move`, { circleId: circleA2 })
      .expect(403);

    const moved = await as(managerA.accessToken)
      .post(`/students/${student.id}/move`, { circleId: circleA2 })
      .expect(200);
    expect(moved.body).toMatchObject({ currentCircleId: circleA2, currentMosqueId: mosqueA });

    expect(
      (await as(teacherA1.accessToken).get(`/students/${student.id}`).expect(403)).body.error.code,
    ).toBe('NOT_ALLOWED');
    await as(teacherA2.accessToken).get(`/students/${student.id}`).expect(200);

    const enrollments = await t.prisma.enrollment.findMany({
      where: { studentId: student.id },
      orderBy: { startedAt: 'asc' },
    });
    expect(enrollments).toEqual([
      expect.objectContaining({ circleId: circleA1, endedAt: expect.any(Date) }),
      expect.objectContaining({ circleId: circleA2, endedAt: null }),
    ]);
    const a1 = await as(teacherA1.accessToken).get(`/circles/${circleA1}/students`).expect(200);
    expect(a1.body.map((s: StudentBody) => s.id)).not.toContain(student.id);
    const a2 = await as(teacherA2.accessToken).get(`/circles/${circleA2}/students`).expect(200);
    expect(a2.body.map((s: StudentBody) => s.id)).toContain(student.id);
  });

  it('removed guardian loses access', async () => {
    const stays = newPhone();
    const leaves = newPhone();
    const created = await addStudent(teacherA1, circleA1, [stays, leaves]);
    const id = created.student.id;
    const token = await redeem(leaves, created.invites[1]?.invite);
    await as(token).get(`/students/${id}`).expect(200);

    await as(teacherA1.accessToken)
      .delete(`/students/${id}/guardians/${await accountIdOf(leaves)}`)
      .expect(204);

    expect((await as(token).get(`/students/${id}`).expect(403)).body.error.code).toBe(
      'NOT_ALLOWED',
    );
    expect((await as(token).get('/me').expect(200)).body.roles).toEqual([]);
    const rows = await t.prisma.studentGuardian.findMany({ where: { studentId: id } });
    expect(rows).toHaveLength(2);
    expect(rows.filter((g) => g.removedAt !== null)).toHaveLength(1);

    const last = await as(teacherA1.accessToken)
      .delete(`/students/${id}/guardians/${await accountIdOf(stays)}`)
      .expect(409);
    expect(last.body.error.code).toBe('LAST_GUARDIAN');
  });

  it('adds a guardian, idempotently for an active one, and reissues their invite', async () => {
    const existing = newPhone();
    const { student } = await addStudent(teacherA1, circleA1, [existing]);
    const added = await as(teacherA1.accessToken)
      .post(`/students/${student.id}/guardians`, { phone: newPhone(), name: 'Guardian' })
      .expect(201);
    expect(added.body.invite.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944/);

    const invitesBefore = await t.prisma.invite.count();
    const again = await as(teacherA1.accessToken)
      .post(`/students/${student.id}/guardians`, {
        phone: existing.replace('+963', '0'),
        name: 'Guardian',
      })
      .expect(201);
    expect(again.body).toEqual({});
    expect(await t.prisma.invite.count()).toBe(invitesBefore);
    expect(await t.prisma.studentGuardian.count({ where: { studentId: student.id } })).toBe(2);

    const accountId = await accountIdOf(existing);
    const reissued = await as(managerA.accessToken)
      .post(`/students/${student.id}/guardians/${accountId}/invite`)
      .expect(201);
    expect(reissued.body.code).toEqual(expect.any(String));
    await as(teacherA2.accessToken)
      .post(`/students/${student.id}/guardians/${accountId}/invite`)
      .expect(403);
    const missing = await as(managerA.accessToken)
      .post(`/students/${student.id}/guardians/${UNKNOWN_ID}/invite`)
      .expect(404);
    expect(missing.body.error.code).toBe('GUARDIAN_NOT_FOUND');
  });

  describe('invite reissue for a guardian who already has a password (an account reset)', () => {
    it("refuses the teacher for the platform admin's number; the admin's password still works", async () => {
      const { student } = await addStudent(teacherA1, circleA1, [newPhone(), admin.phone]);
      for (const by of [teacherA1, managerA]) {
        const r = await as(by.accessToken)
          .post(`/students/${student.id}/guardians/${admin.accountId}/invite`)
          .expect(409);
        expect(r.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
      }
      expect(await t.prisma.invite.count({ where: { accountId: admin.accountId } })).toBe(0);
      await http()
        .post('/api/v1/auth/login')
        .send({ phone: admin.phone, password: admin.password })
        .expect(200);
    });

    it('refuses the teacher and the manager, even for a guardian confined to the mosque', async () => {
      const { student, guardianPhone } = await studentWithGuardian();
      const guardianId = await accountIdOf(guardianPhone);
      const path = `/students/${student.id}/guardians/${guardianId}/invite`;
      const before = await t.prisma.invite.count({ where: { accountId: guardianId } });
      for (const by of [teacherA1, managerA]) {
        const r = await as(by.accessToken).post(path).expect(409);
        expect(r.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
      }
      expect(await t.prisma.invite.count({ where: { accountId: guardianId } })).toBe(before);
    });

    it('refuses a manager who adds an account with a password and no roles to take it over', async () => {
      const former = await seedLoggedIn(t, newPhone());
      const { student: dummy } = await addStudent(managerB, circleB1, [former.phone]);
      const r = await as(managerB.accessToken)
        .post(`/students/${dummy.id}/guardians/${former.accountId}/invite`)
        .expect(409);
      expect(r.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
      expect(await t.prisma.invite.count({ where: { accountId: former.accountId } })).toBe(0);
      await http()
        .post('/api/v1/auth/login')
        .send({ phone: former.phone, password: former.password })
        .expect(200);
    });

    it('refuses the manager for a guardian who also teaches in another mosque', async () => {
      const { student } = await addStudent(teacherA1, circleA1, [newPhone(), teacherB1.phone]);
      const r = await as(managerA.accessToken)
        .post(`/students/${student.id}/guardians/${teacherB1.accountId}/invite`)
        .expect(409);
      expect(r.body.error.code).toBe('ACCOUNT_ALREADY_ACTIVE');
    });
  });

  it('withholds guardian codes for an unredeemed manager of another mosque', async () => {
    const pendingPhone = newPhone();
    const created = await as(admin.accessToken)
      .post('/admin/mosques', {
        name: 'Pending mosque',
        managerPhone: pendingPhone,
        managerName: 'Pending',
      })
      .expect(201);
    const originalCode = created.body.invite.code as string;

    const withPending = await addStudent(teacherA1, circleA1, [pendingPhone]);
    expect(withPending.invites).toEqual([{ phone: pendingPhone, inviteWithheld: true }]);

    const { student } = await addStudent(teacherA1, circleA1);
    const added = await as(teacherA1.accessToken)
      .post(`/students/${student.id}/guardians`, { phone: pendingPhone, name: 'Guardian' })
      .expect(201);
    expect(added.body).toEqual({ inviteWithheld: true });

    const accountId = await accountIdOf(pendingPhone);
    for (const by of [teacherA1, managerA]) {
      const r = await as(by.accessToken)
        .post(`/students/${student.id}/guardians/${accountId}/invite`)
        .expect(201);
      expect(r.body).toEqual({ inviteWithheld: true });
    }

    const redeemed = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone: pendingPhone, code: originalCode, password: 'pending-pass' })
      .expect(200);
    const me = await as(redeemed.body.accessToken as string)
      .get('/me')
      .expect(200);
    expect(me.body.roles).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ role: 'MANAGER', mosqueName: 'Pending mosque' }),
        expect.objectContaining({ role: 'GUARDIAN', studentId: student.id }),
        expect.objectContaining({ role: 'GUARDIAN', studentId: withPending.student.id }),
      ]),
    );
  });

  it("withholds from a teacher the code of their own mosque's unredeemed manager", async () => {
    const managerPhone = newPhone();
    const created = await as(admin.accessToken)
      .post('/admin/mosques', { name: 'Mosque M', managerPhone, managerName: 'Manager M' })
      .expect(201);
    const mosqueM = created.body.mosque.id as string;
    const originalCode = created.body.invite.code as string;
    // The manager has not logged in yet, so the circle is seeded directly.
    const teacherM = await seedLoggedIn(t, '+963944500008');
    const circleM = newId();
    await t.prisma.circle.create({
      data: {
        id: circleM,
        mosqueId: mosqueM,
        name: 'M circle',
        teacherAccountId: teacherM.accountId,
        scheduleDays: [0],
        createdAt: new Date(),
      },
    });

    const r = await addStudent(teacherM, circleM, [managerPhone]);
    expect(r.invites).toEqual([{ phone: managerPhone, inviteWithheld: true }]);
    await http()
      .post('/api/v1/auth/redeem')
      .send({ phone: managerPhone, code: originalCode, password: 'manager-pass' })
      .expect(200);
  });

  it('withholds a teacher reissue for an unredeemed co-teacher; the manager reissue issues', async () => {
    const coTeacherPhone = newPhone();
    const circle = await as(managerA.accessToken)
      .post(`/mosques/${mosqueA}/circles`, {
        name: 'Co-teacher circle',
        teacherPhone: coTeacherPhone,
        teacherName: 'Co-teacher',
        scheduleDays: [1],
      })
      .expect(201);
    const originalCode = circle.body.invite.code as string;

    const { student, invites } = await addStudent(teacherA1, circleA1, [
      newPhone(),
      coTeacherPhone,
    ]);
    expect(invites[1]).toEqual({ phone: coTeacherPhone, inviteWithheld: true });
    const accountId = await accountIdOf(coTeacherPhone);
    const path = `/students/${student.id}/guardians/${accountId}/invite`;

    const byTeacher = await as(teacherA1.accessToken).post(path).expect(201);
    expect(byTeacher.body).toEqual({ inviteWithheld: true });
    const open = await t.prisma.invite.findMany({
      where: { accountId, usedAt: null, revokedAt: null },
    });
    expect(open).toHaveLength(1);

    const byManager = await as(managerA.accessToken).post(path).expect(201);
    expect(byManager.body.code).toEqual(expect.any(String));
    expect(byManager.body.code).not.toBe(originalCode);
  });

  it('never leaves an active student in an archived circle (archive vs. add/move race)', async () => {
    for (let round = 0; round < 3; round++) {
      const target = await createCircle(managerA, mosqueA, teacherA2.phone);
      const { student } = await addStudent(teacherA1, circleA1);
      const results = await Promise.all([
        as(managerA.accessToken).post(`/circles/${target}/archive`),
        as(teacherA2.accessToken).post(`/circles/${target}/students`, {
          fullName: 'Racer',
          gender: 'MALE',
          guardians: named([newPhone()]),
        }),
        as(managerA.accessToken).post(`/students/${student.id}/move`, { circleId: target }),
      ]);
      for (const r of results) expect([200, 201, 409]).toContain(r.status);
      const circle = await t.prisma.circle.findUniqueOrThrow({ where: { id: target } });
      const inside = await t.prisma.student.count({
        where: { currentCircleId: target, status: 'ACTIVE' },
      });
      if (circle.status === 'ARCHIVED') expect(inside).toBe(0);
    }
  });

  it('serializes concurrent writes to one student', async () => {
    const phone = newPhone();
    const { student } = await addStudent(teacherA1, circleA1);
    const adds = await Promise.all([
      as(teacherA1.accessToken).post(`/students/${student.id}/guardians`, {
        phone,
        name: 'Guardian',
      }),
      as(managerA.accessToken).post(`/students/${student.id}/guardians`, {
        phone,
        name: 'Guardian',
      }),
    ]);
    expect(adds.map((r) => r.status)).toEqual([201, 201]);
    const accountId = await accountIdOf(phone);
    expect(
      await t.prisma.studentGuardian.count({
        where: { studentId: student.id, accountId, removedAt: null },
      }),
    ).toBe(1);

    const moves = await Promise.all([
      as(managerA.accessToken).post(`/students/${student.id}/move`, { circleId: circleA2 }),
      as(managerA.accessToken).post(`/students/${student.id}/move`, { circleId: circleA2 }),
      as(managerA.accessToken).patch(`/students/${student.id}`, { fullName: 'Renamed' }),
    ]);
    expect(moves.map((r) => r.status)).toEqual([200, 200, 200]);
    const row = await t.prisma.student.findUniqueOrThrow({ where: { id: student.id } });
    const open = await t.prisma.enrollment.findMany({
      where: { studentId: student.id, endedAt: null },
    });
    expect(row).toMatchObject({ currentCircleId: circleA2, fullName: 'Renamed' });
    expect(open).toEqual([expect.objectContaining({ circleId: circleA2 })]);
  });

  it('renames: circle teacher and manager yes, another teacher no', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    const r = await as(teacherA1.accessToken)
      .patch(`/students/${student.id}`, { fullName: ' Omar Hasan ' })
      .expect(200);
    expect(r.body.fullName).toBe('Omar Hasan');
    await as(managerA.accessToken).patch(`/students/${student.id}`, { fullName: 'O' }).expect(200);
    await as(teacherA2.accessToken).patch(`/students/${student.id}`, { fullName: 'X' }).expect(403);
  });

  it('patch updates gender only', async () => {
    const { student } = await addStudent(teacherA1, circleA1, [newPhone()], 'Sara');
    const r = await as(teacherA1.accessToken)
      .patch(`/students/${student.id}`, { gender: 'FEMALE' })
      .expect(200);
    expect(r.body).toMatchObject({ fullName: 'Sara', gender: 'FEMALE' });
    const both = await as(managerA.accessToken)
      .patch(`/students/${student.id}`, { fullName: 'Sara Ali', gender: 'MALE' })
      .expect(200);
    expect(both.body).toMatchObject({ fullName: 'Sara Ali', gender: 'MALE' });
    await as(teacherA2.accessToken)
      .patch(`/students/${student.id}`, { gender: 'FEMALE' })
      .expect(403);
    const invalid = await as(teacherA1.accessToken)
      .patch(`/students/${student.id}`, { gender: null })
      .expect(400);
    expect(invalid.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('patch with empty body is 400', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    const r = await as(teacherA1.accessToken).patch(`/students/${student.id}`, {}).expect(400);
    expect(r.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('deactivate ends the enrollment, keeps the mosque, and locks out the old teacher', async () => {
    const { student, guardianToken } = await studentWithGuardian();
    await as(teacherA1.accessToken).post(`/students/${student.id}/deactivate`).expect(403);

    const r = await as(managerA.accessToken).post(`/students/${student.id}/deactivate`).expect(200);
    expect(r.body).toMatchObject({
      status: 'INACTIVE',
      currentCircleId: null,
      currentMosqueId: mosqueA,
    });
    await as(managerA.accessToken).post(`/students/${student.id}/deactivate`).expect(200);
    expect(
      await t.prisma.enrollment.count({ where: { studentId: student.id, endedAt: null } }),
    ).toBe(0);

    await as(managerA.accessToken).get(`/students/${student.id}`).expect(200);
    await as(guardianToken).get(`/students/${student.id}`).expect(200);
    await as(teacherA1.accessToken).get(`/students/${student.id}`).expect(403);
    const listed = await as(managerA.accessToken).get(`/mosques/${mosqueA}/students`).expect(200);
    expect(listed.body).toEqual(
      expect.arrayContaining([expect.objectContaining({ id: student.id, status: 'INACTIVE' })]),
    );
    const renamed = await as(managerA.accessToken)
      .patch(`/students/${student.id}`, { fullName: 'X' })
      .expect(409);
    expect(renamed.body.error.code).toBe('STUDENT_INACTIVE');
  });

  describe('reactivate', () => {
    async function deactivated() {
      const made = await studentWithGuardian();
      await as(managerA.accessToken).post(`/students/${made.student.id}/deactivate`).expect(200);
      return made;
    }

    it('puts a deactivated student back in a circle, with its guardians and a Revision row', async () => {
      const { student, guardianToken, guardianPhone } = await deactivated();
      const r = await as(managerA.accessToken)
        .post(`/students/${student.id}/reactivate`, { circleId: circleA2 })
        .expect(200);
      expect(r.body).toEqual({
        ...student,
        view: 'current',
        status: 'ACTIVE',
        currentCircleId: circleA2,
        currentMosqueId: mosqueA,
        guardians: [expect.objectContaining({ phone: guardianPhone })],
      });
      const enrollments = await t.prisma.enrollment.findMany({
        where: { studentId: student.id },
        orderBy: { startedAt: 'asc' },
      });
      expect(enrollments.map((e) => [e.circleId, e.endedAt === null])).toEqual([
        [circleA1, false],
        [circleA2, true],
      ]);
      const revisions = await t.prisma.revision.findMany({ where: { entityId: student.id } });
      expect(revisions).toEqual([
        expect.objectContaining({
          entityType: 'STUDENT',
          editedBy: managerA.accountId,
          before: { status: 'INACTIVE', currentCircleId: null },
          after: { status: 'ACTIVE', currentCircleId: circleA2 },
        }),
      ]);
      await as(teacherA2.accessToken).get(`/students/${student.id}`).expect(200);
      await as(guardianToken).get(`/students/${student.id}`).expect(200);
    });

    it('is for the manager of its last mosque only', async () => {
      const { student, guardianToken } = await deactivated();
      for (const token of [
        teacherA1.accessToken,
        managerB.accessToken,
        guardianToken,
        admin.accessToken,
      ]) {
        const r = await as(token)
          .post(`/students/${student.id}/reactivate`, { circleId: circleA1 })
          .expect(403);
        expect(r.body.error.code).toBe('NOT_ALLOWED');
      }
    });

    it('refuses an active student (409), a circle of another mosque (400), an unknown circle (404)', async () => {
      const { student: active } = await addStudent(teacherA1, circleA1);
      const again = await as(managerA.accessToken)
        .post(`/students/${active.id}/reactivate`, { circleId: circleA2 })
        .expect(409);
      expect(again.body.error.code).toBe('STUDENT_ALREADY_ACTIVE');

      const { student } = await deactivated();
      const elsewhere = await as(managerA.accessToken)
        .post(`/students/${student.id}/reactivate`, { circleId: circleB1 })
        .expect(400);
      expect(elsewhere.body.error.code).toBe('CIRCLE_NOT_IN_MOSQUE');
      const unknown = await as(managerA.accessToken)
        .post(`/students/${student.id}/reactivate`, { circleId: UNKNOWN_ID })
        .expect(404);
      expect(unknown.body.error.code).toBe('CIRCLE_NOT_FOUND');
      await as(managerA.accessToken)
        .post(`/students/${student.id}/reactivate`, { circleId: 'nope' })
        .expect(400);
    });

    it('refuses an archived circle with 409 CIRCLE_ARCHIVED', async () => {
      const spare = await createCircle(managerA, mosqueA, teacherA2.phone);
      const { student } = await deactivated();
      await as(managerA.accessToken).post(`/circles/${spare}/archive`).expect(200);
      const r = await as(managerA.accessToken)
        .post(`/students/${student.id}/reactivate`, { circleId: spare })
        .expect(409);
      expect(r.body.error.code).toBe('CIRCLE_ARCHIVED');
    });
  });

  it('lists mosque students to its manager only', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    const r = await as(managerA.accessToken).get(`/mosques/${mosqueA}/students`).expect(200);
    expect(r.body.map((s: StudentBody) => s.id)).toContain(student.id);
    for (const outsider of [teacherA1, managerB, admin]) {
      await as(outsider.accessToken).get(`/mosques/${mosqueA}/students`).expect(403);
    }
    await as(teacherA2.accessToken).get(`/circles/${circleA1}/students`).expect(403);
  });

  it("an old mosque's manager sees the student and only the records made in their mosque", async () => {
    const { student, guardianToken } = await studentWithGuardian(circleA1);
    // Simulate a past stay in mosque B (transfers arrive in Task 12): a closed enrollment.
    await t.prisma.enrollment.create({
      data: {
        id: newId(),
        studentId: student.id,
        circleId: circleB1,
        mosqueId: mosqueB,
        startedAt: new Date('2026-01-01T00:00:00Z'),
        endedAt: new Date('2026-06-01T00:00:00Z'),
      },
    });
    const history = await as(managerB.accessToken).get(`/students/${student.id}`).expect(200);
    expect(history.body).toEqual({
      view: 'history',
      id: student.id,
      fullName: 'Omar',
      status: 'ACTIVE',
    });
    const current = await as(managerA.accessToken).get(`/students/${student.id}`).expect(200);
    expect(current.body).toMatchObject({
      view: 'current',
      currentMosqueId: mosqueA,
      guardians: expect.any(Array),
    });
    await as(teacherB1.accessToken).get(`/students/${student.id}`).expect(403);

    const canView = async (who: string, mosqueId: string) =>
      (await as(who).get(`/test/students/${student.id}/records/${mosqueId}`).expect(200)).body
        .allowed as boolean;
    expect(await canView(managerB.accessToken, mosqueB)).toBe(true);
    expect(await canView(managerB.accessToken, mosqueA)).toBe(false);
    expect(await canView(managerA.accessToken, mosqueB)).toBe(true);
    expect(await canView(teacherA1.accessToken, mosqueB)).toBe(true);
    expect(await canView(guardianToken, mosqueB)).toBe(true);
    expect(await canView(teacherB1.accessToken, mosqueB)).toBe(false);
    expect(await canView(teacherA2.accessToken, mosqueA)).toBe(false);
  });

  it('the database refuses a second open enrollment or active guardianship', async () => {
    const { student } = await addStudent(teacherA1, circleA1);
    await expect(
      t.prisma.enrollment.create({
        data: {
          id: newId(),
          studentId: student.id,
          circleId: circleA2,
          mosqueId: mosqueA,
          startedAt: new Date(),
        },
      }),
    ).rejects.toMatchObject({ code: 'P2002' });
    const guardian = await t.prisma.studentGuardian.findFirstOrThrow({
      where: { studentId: student.id },
    });
    await expect(
      t.prisma.studentGuardian.create({
        data: { ...guardian, id: newId() },
      }),
    ).rejects.toMatchObject({ code: 'P2002' });
  });

  it('refuses every write while the mosque is deactivated, but not reads', async () => {
    const managerC = await seedLoggedIn(t, '+963944500006');
    const teacherC = await seedLoggedIn(t, '+963944500007');
    const mosqueC = await createMosque('Mosque C', managerC.phone);
    const circleC = await createCircle(managerC, mosqueC, teacherC.phone);
    const circleC2 = await createCircle(managerC, mosqueC, teacherC.phone);
    const guardianPhone = newPhone();
    const { student } = await addStudent(teacherC, circleC, [guardianPhone, newPhone()]);
    const guardianId = await accountIdOf(guardianPhone);
    await as(admin.accessToken).post(`/admin/mosques/${mosqueC}/deactivate`).expect(200);

    const writes = [
      () =>
        as(teacherC.accessToken).post(`/circles/${circleC}/students`, {
          fullName: 'X',
          gender: 'MALE',
          guardians: named([newPhone()]),
        }),
      () => as(managerC.accessToken).patch(`/students/${student.id}`, { fullName: 'X' }),
      () => as(managerC.accessToken).post(`/students/${student.id}/move`, { circleId: circleC2 }),
      () => as(managerC.accessToken).post(`/students/${student.id}/deactivate`),
      () =>
        as(managerC.accessToken).post(`/students/${student.id}/reactivate`, { circleId: circleC2 }),
      () =>
        as(managerC.accessToken).post(`/students/${student.id}/guardians`, {
          phone: newPhone(),
          name: 'Guardian',
        }),
      () => as(managerC.accessToken).delete(`/students/${student.id}/guardians/${guardianId}`),
      () => as(managerC.accessToken).post(`/students/${student.id}/guardians/${guardianId}/invite`),
    ];
    for (const write of writes) {
      const r = await write().expect(409);
      expect(r.body.error.code).toBe('MOSQUE_DEACTIVATED');
    }
    await as(managerC.accessToken).get(`/students/${student.id}`).expect(200);
    await as(managerC.accessToken).get(`/mosques/${mosqueC}/students`).expect(200);
    await as(teacherC.accessToken).get(`/circles/${circleC}/students`).expect(200);
  });
});
