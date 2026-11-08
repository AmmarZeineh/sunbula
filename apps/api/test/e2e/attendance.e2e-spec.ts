import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import { NOTIFICATION_OUTBOX } from '../../src/shared/application/notification-outbox.port';
import { CLOCK } from '../../src/shared/domain/clock';
import { RecordingOutbox } from '../support/attendance-fakes';
import { bearer, seedAccount } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { createTestApp, type TestApp } from '../support/test-app';

// 23:30 in Damascus on Wednesday 2026-11-04.
const WEDNESDAY_LATE = new Date('2026-11-04T20:30:00Z');
// Students join their circles well before the sessions under test.
const JOINING = new Date('2026-10-20T09:00:00Z');
const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

interface SessionBody {
  id: string;
  circleId: string;
  mosqueId: string;
  date: string;
  kind: 'SCHEDULED' | 'EXTRA';
  openedBy: string;
  openedAt: string;
}

interface RecordBody {
  id: string;
  sessionId: string;
  studentId: string;
  mosqueId: string;
  status: string;
  recordedBy: string;
  recordedAt: string;
  updatedAt: string;
}

/** Fails with the response body, which says why, when the status is not the expected one. */
function expectStatus(r: request.Response, status: number): request.Response {
  if (r.status !== status) {
    throw new Error(`expected ${status}, got ${r.status}: ${JSON.stringify(r.body)}`);
  }
  return r;
}

async function expectError(
  pending: Promise<request.Response>,
  status: number,
  code: string,
): Promise<void> {
  const r = await pending;
  expect({ status: r.status, code: r.body?.error?.code }).toEqual({ status, code });
}

describe('sessions and attendance', () => {
  let t: TestApp;
  const clock = new FixedClock(JOINING);
  const outbox = new RecordingOutbox();
  let admin: string;
  let managerA: string;
  let managerB: string;
  let teacherA: string;
  let teacherA2: string;
  let teacherB: string;
  let mosqueA: string;
  let mosqueB: string;
  let circleB: string;
  let phoneSeq = 0;

  const newPhone = () => `+96394490${String(++phoneSeq).padStart(4, '0')}`;
  const http = () => request(t.app.getHttpServer());
  /** Requests as the account, with an access token valid at the clock's current time. */
  const as = (accountId: string) => {
    const auth = async () =>
      bearer(await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(accountId));
    return {
      get: async (path: string): Promise<request.Response> =>
        http()
          .get(`/api/v1${path}`)
          .set(await auth()),
      post: async (path: string, body?: object): Promise<request.Response> => {
        const pending = http()
          .post(`/api/v1${path}`)
          .set(await auth());
        return body === undefined ? pending : pending.send(body);
      },
      put: async (path: string, body: object): Promise<request.Response> =>
        http()
          .put(`/api/v1${path}`)
          .set(await auth())
          .send(body),
    };
  };

  async function createCircle(by: string, mosqueId: string, teacherPhone: string) {
    const r = expectStatus(
      await as(by).post(`/mosques/${mosqueId}/circles`, {
        name: 'Circle',
        teacherPhone,
        teacherName: 'Teacher',
        scheduleDays: [3],
      }),
      201,
    );
    return (r.body as { circle: { id: string } }).circle.id;
  }

  /** A student with one new guardian (no password: requests are signed directly). */
  async function addStudent(circleId: string, by = teacherA) {
    const phone = newPhone();
    const r = expectStatus(
      await as(by).post(`/circles/${circleId}/students`, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [{ phone, name: 'Guardian' }],
      }),
      201,
    );
    const guardian = await t.prisma.account.findUniqueOrThrow({ where: { phone } });
    return { id: (r.body as { student: { id: string } }).student.id, guardian: guardian.id };
  }

  /** A new Wednesday circle of teacher A whose `count` students joined on JOINING. */
  async function freshCircle(count = 2) {
    clock.set(JOINING);
    const circleId = await createCircle(managerA, mosqueA, '+963944800003');
    const students = [];
    for (let i = 0; i < count; i++) students.push(await addStudent(circleId));
    clock.set(WEDNESDAY_LATE);
    return { circleId, students };
  }

  async function openSession(circleId: string, body?: object, by = teacherA) {
    const r = expectStatus(await as(by).post(`/circles/${circleId}/sessions`, body), 201);
    return r.body as SessionBody;
  }

  const saveAttendance = (sessionId: string, records: object[], by = teacherA) =>
    as(by).put(`/sessions/${sessionId}/attendance`, { records });

  beforeAll(async () => {
    t = await createTestApp({
      overrides: [
        { provide: CLOCK, useValue: clock },
        { provide: NOTIFICATION_OUTBOX, useValue: outbox },
      ],
    });
    admin = (await seedAccount(t, '+963944800000', { isPlatformAdmin: true })).accountId;
    managerA = (await seedAccount(t, '+963944800001')).accountId;
    managerB = (await seedAccount(t, '+963944800002')).accountId;
    teacherA = (await seedAccount(t, '+963944800003')).accountId;
    teacherA2 = (await seedAccount(t, '+963944800004')).accountId;
    teacherB = (await seedAccount(t, '+963944800005')).accountId;
    const createMosque = async (name: string, managerPhone: string) => {
      const r = expectStatus(
        await as(admin).post('/admin/mosques', { name, managerPhone, managerName: 'Manager' }),
        201,
      );
      return (r.body as { mosque: { id: string } }).mosque.id;
    };
    mosqueA = await createMosque('Mosque A', '+963944800001');
    mosqueB = await createMosque('Mosque B', '+963944800002');
    await createCircle(managerA, mosqueA, '+963944800004'); // teacher A2 teaches another circle
    circleB = await createCircle(managerB, mosqueB, '+963944800005');
  });
  afterAll(async () => {
    await t.close();
  });
  beforeEach(() => {
    outbox.events.length = 0;
  });

  it('at 2026-11-04T20:30Z today is 2026-11-04 (Wednesday) and scheduled for [3]', async () => {
    const { circleId, students } = await freshCircle();
    const r = expectStatus(await as(teacherA).get(`/circles/${circleId}/sessions/today`), 200);
    expect(r.body).toEqual({
      date: '2026-11-04',
      scheduled: true,
      session: null,
      students: students.map((s) => ({ id: s.id, fullName: 'Omar' })),
    });

    const session = await openSession(circleId);
    expectStatus(
      await saveAttendance(session.id, [{ studentId: students[0]?.id, status: 'LATE' }]),
      200,
    );
    const after = expectStatus(await as(managerA).get(`/circles/${circleId}/sessions/today`), 200);
    expect(after.body).toEqual({
      date: '2026-11-04',
      scheduled: true,
      session,
      students: [
        { id: students[0]?.id, fullName: 'Omar', status: 'LATE' },
        { id: students[1]?.id, fullName: 'Omar' },
      ],
    });
  });

  it('at 2026-11-04T21:30Z today is 2026-11-05', async () => {
    const { circleId } = await freshCircle(0);
    clock.set(new Date('2026-11-04T21:30:00Z'));
    const r = expectStatus(await as(teacherA).get(`/circles/${circleId}/sessions/today`), 200);
    expect(r.body).toMatchObject({ date: '2026-11-05', scheduled: false, session: null });
    // POST without a body opens today's session.
    expect(await openSession(circleId)).toMatchObject({ date: '2026-11-05', kind: 'EXTRA' });
  });

  it('opening the same date twice returns the same session id', async () => {
    const { circleId } = await freshCircle(0);
    const first = await openSession(circleId);
    expect(first).toEqual({
      id: expect.any(String),
      circleId,
      mosqueId: mosqueA,
      date: '2026-11-04',
      kind: 'SCHEDULED',
      openedBy: teacherA,
      openedAt: WEDNESDAY_LATE.toISOString(),
    });
    const [again, retried] = await Promise.all([
      openSession(circleId, { date: '2026-11-04' }, managerA),
      openSession(circleId, {}),
    ]);
    expect(again).toEqual(first);
    expect(retried).toEqual(first);
    expect(await t.prisma.session.count({ where: { circleId } })).toBe(1);
  });

  it('opening 8 days ago → 400 SESSION_DATE_OUT_OF_RANGE', async () => {
    const { circleId } = await freshCircle(0);
    const open = (date: string) => as(teacherA).post(`/circles/${circleId}/sessions`, { date });
    await expectError(open('2026-10-27'), 400, 'SESSION_DATE_OUT_OF_RANGE');
    await expectError(open('2026-11-05'), 400, 'SESSION_DATE_OUT_OF_RANGE');
    await expectError(open('2026-02-30'), 400, 'INVALID_DATE');
    await expectError(open('4/11/2026'), 400, 'VALIDATION_FAILED');
    expect(await openSession(circleId, { date: '2026-10-28' })).toMatchObject({
      date: '2026-10-28',
      kind: 'SCHEDULED',
    });
    expect(await t.prisma.session.count({ where: { circleId } })).toBe(1);
  });

  it('teacher edits own attendance after 25h → 403 EDIT_WINDOW_CLOSED; manager can; revision row written', async () => {
    const { circleId, students } = await freshCircle(1);
    const studentId = students[0]?.id;
    const session = await openSession(circleId);
    const created = expectStatus(
      await saveAttendance(session.id, [{ studentId, status: 'PRESENT' }]),
      200,
    );
    const record = (created.body as { records: RecordBody[] }).records[0];
    expect(record).toEqual({
      id: expect.any(String),
      sessionId: session.id,
      studentId,
      mosqueId: mosqueA,
      status: 'PRESENT',
      recordedBy: teacherA,
      recordedAt: WEDNESDAY_LATE.toISOString(),
      updatedAt: WEDNESDAY_LATE.toISOString(),
    });

    clock.set(new Date(WEDNESDAY_LATE.getTime() + 25 * 3_600_000));
    await expectError(
      saveAttendance(session.id, [{ studentId, status: 'LATE' }]),
      403,
      'EDIT_WINDOW_CLOSED',
    );
    expect(await t.prisma.revision.count({ where: { entityId: record?.id } })).toBe(0);

    const corrected = expectStatus(
      await saveAttendance(session.id, [{ studentId, status: 'LATE' }], managerA),
      200,
    );
    expect(corrected.body.records[0]).toEqual({
      ...record,
      status: 'LATE',
      updatedAt: clock.now().toISOString(),
    });
    const revisions = await t.prisma.revision.findMany({ where: { entityId: record?.id } });
    expect(revisions).toEqual([
      {
        id: expect.any(String),
        entityType: 'ATTENDANCE',
        entityId: record?.id,
        editedBy: managerA,
        editedAt: clock.now(),
        before: { status: 'PRESENT' },
        after: { status: 'LATE' },
      },
    ]);
  });

  it('marking ABSENT enqueues exactly one ABSENCE_RECORDED; re-saving ABSENT enqueues none', async () => {
    const { circleId, students } = await freshCircle(2);
    const [absent, present] = students;
    const session = await openSession(circleId);
    const body = [
      { studentId: absent?.id, status: 'ABSENT' },
      { studentId: present?.id, status: 'PRESENT' },
    ];
    // A double tap: both saves serialize on the session lock; the second changes nothing.
    const [first, second] = await Promise.all([
      saveAttendance(session.id, body),
      saveAttendance(session.id, body),
    ]);
    expect([first.status, second.status]).toEqual([200, 200]);
    expect(second.body).toEqual(first.body);
    expectStatus(await saveAttendance(session.id, body), 200);
    expect(outbox.events).toEqual([
      {
        type: 'ABSENCE_RECORDED',
        payload: { studentId: absent?.id, sessionId: session.id, circleId, date: '2026-11-04' },
      },
    ]);
    expect(await t.prisma.attendanceRecord.count({ where: { sessionId: session.id } })).toBe(2);
    const recordIds = (first.body as { records: RecordBody[] }).records.map((r) => r.id);
    expect(await t.prisma.revision.count({ where: { entityId: { in: recordIds } } })).toBe(0);

    // A correction into ABSENT is a new absence and enqueues again.
    expectStatus(
      await saveAttendance(session.id, [{ studentId: present?.id, status: 'ABSENT' }]),
      200,
    );
    expect(outbox.events.map((e) => e.payload)).toEqual([
      expect.objectContaining({ studentId: absent?.id }),
      expect.objectContaining({ studentId: present?.id }),
    ]);
  });

  it('student not in circle → 400 STUDENT_NOT_IN_CIRCLE', async () => {
    const { circleId, students } = await freshCircle(1);
    const elsewhere = await addStudent(circleB, teacherB);
    const session = await openSession(circleId);
    for (const studentId of [elsewhere.id, UNKNOWN_ID]) {
      await expectError(
        saveAttendance(session.id, [
          { studentId: students[0]?.id, status: 'PRESENT' },
          { studentId, status: 'PRESENT' },
        ]),
        400,
        'STUDENT_NOT_IN_CIRCLE',
      );
    }
    expect(await t.prisma.attendanceRecord.count({ where: { sessionId: session.id } })).toBe(0);
    // A student who joined today was not in the circle a week ago.
    const lastWeek = await openSession(circleId, { date: '2026-10-28' });
    const newcomer = await addStudent(circleId);
    await expectError(
      saveAttendance(lastWeek.id, [{ studentId: newcomer.id, status: 'PRESENT' }]),
      400,
      'STUDENT_NOT_IN_CIRCLE',
    );
  });

  it('rejects malformed requests → 400 VALIDATION_FAILED; unknown session → 404', async () => {
    const { circleId, students } = await freshCircle(1);
    const session = await openSession(circleId);
    const studentId = students[0]?.id;
    for (const records of [
      [],
      [{ studentId, status: 'SICK' }],
      [{ studentId: 'nope', status: 'PRESENT' }],
      [
        { studentId, status: 'PRESENT' },
        { studentId, status: 'ABSENT' },
      ],
    ]) {
      await expectError(saveAttendance(session.id, records), 400, 'VALIDATION_FAILED');
    }
    await expectError(
      saveAttendance(UNKNOWN_ID, [{ studentId, status: 'PRESENT' }]),
      404,
      'SESSION_NOT_FOUND',
    );
    await expectError(
      saveAttendance('nope', [{ studentId, status: 'PRESENT' }]),
      400,
      'VALIDATION_FAILED',
    );
    for (const query of ['', '?month=2026-13', '?month=2026-1']) {
      await expectError(
        as(teacherA).get(`/students/${studentId}/attendance${query}`),
        400,
        'VALIDATION_FAILED',
      );
    }
    await expectError(
      as(teacherA).get(`/circles/${UNKNOWN_ID}/sessions/today`),
      404,
      'CIRCLE_NOT_FOUND',
    );
  });

  it('forbids the teacher of another circle, other mosques and guardians', async () => {
    const { circleId, students } = await freshCircle(1);
    const student = students[0];
    const session = await openSession(circleId);
    for (const who of [teacherA2, teacherB, managerB, student?.guardian ?? '']) {
      await expectError(as(who).get(`/circles/${circleId}/sessions/today`), 403, 'NOT_ALLOWED');
      await expectError(as(who).post(`/circles/${circleId}/sessions`, {}), 403, 'NOT_ALLOWED');
      await expectError(
        saveAttendance(session.id, [{ studentId: student?.id, status: 'PRESENT' }], who),
        403,
        'NOT_ALLOWED',
      );
    }
    for (const who of [teacherA2, teacherB, managerB]) {
      await expectError(
        as(who).get(`/students/${student?.id}/attendance?month=2026-11`),
        403,
        'NOT_ALLOWED',
      );
    }
  });

  it('refuses a new record for an inactive student → 409 STUDENT_INACTIVE', async () => {
    const { circleId, students } = await freshCircle(1);
    const studentId = students[0]?.id;
    const session = await openSession(circleId);
    expectStatus(await as(managerA).post(`/students/${studentId}/deactivate`), 200);
    await expectError(
      saveAttendance(session.id, [{ studentId, status: 'PRESENT' }], managerA),
      409,
      'STUDENT_INACTIVE',
    );
  });

  it('after a transfer A→B the old mosque cannot create backdated records; it can still correct its own', async () => {
    const { circleId, students } = await freshCircle(1);
    const student = students[0];
    const studentId = student?.id ?? '';
    const today = await openSession(circleId);
    const saved = expectStatus(
      await saveAttendance(today.id, [{ studentId, status: 'PRESENT' }]),
      200,
    );
    const record = (saved.body as { records: RecordBody[] }).records[0];

    // Thursday 12:00 Damascus, 15.5h after the record: transferred to mosque B.
    clock.set(new Date('2026-11-05T09:00:00Z'));
    const code = expectStatus(
      await as(managerA).post(`/students/${studentId}/transfer-codes`),
      201,
    );
    expectStatus(
      await as(managerB).post(`/mosques/${mosqueB}/transfers`, {
        code: code.body.code,
        circleId: circleB,
      }),
      201,
    );
    outbox.events.length = 0;

    // The old enrollment covers Monday 2026-11-02, but the student left the mosque.
    const backdated = await openSession(circleId, { date: '2026-11-02' });
    await expectError(
      saveAttendance(backdated.id, [{ studentId, status: 'ABSENT' }]),
      400,
      'STUDENT_NOT_IN_CIRCLE',
    );
    expect(outbox.events).toEqual([]);
    expect(await t.prisma.attendanceRecord.count({ where: { sessionId: backdated.id } })).toBe(0);

    // Correcting the pre-transfer record within 24h is the mosque's own record: allowed.
    const corrected = expectStatus(
      await saveAttendance(today.id, [{ studentId, status: 'LATE' }]),
      200,
    );
    expect(corrected.body.records[0]).toMatchObject({
      id: record?.id,
      mosqueId: mosqueA,
      status: 'LATE',
    });
    expect(await t.prisma.revision.count({ where: { entityId: record?.id } })).toBe(1);
  });

  it("lists a student's month by date; after a transfer the old mosque sees only its records", async () => {
    const { circleId, students } = await freshCircle(1);
    const student = students[0];
    const studentId = student?.id ?? '';
    const guardian = student?.guardian ?? '';
    const today = await openSession(circleId);
    const sunday = await openSession(circleId, { date: '2026-11-01' });
    const october = await openSession(circleId, { date: '2026-10-31' });
    for (const s of [today, sunday, october]) {
      expectStatus(await saveAttendance(s.id, [{ studentId, status: 'PRESENT' }]), 200);
    }

    // Transferred to mosque B on Thursday, then recorded there.
    clock.set(new Date('2026-11-05T09:00:00Z'));
    const code = expectStatus(
      await as(managerA).post(`/students/${studentId}/transfer-codes`),
      201,
    );
    expectStatus(
      await as(managerB).post(`/mosques/${mosqueB}/transfers`, {
        code: code.body.code,
        circleId: circleB,
      }),
      201,
    );
    const bSession = await openSession(circleB, {}, teacherB);
    expectStatus(
      await saveAttendance(bSession.id, [{ studentId, status: 'ABSENT' }], teacherB),
      200,
    );

    const november = async (who: string) => {
      const r = expectStatus(
        await as(who).get(`/students/${studentId}/attendance?month=2026-11`),
        200,
      );
      return (r.body as { date: string; mosqueId: string }[]).map((e) => [e.date, e.mosqueId]);
    };
    const inA = [
      ['2026-11-01', mosqueA],
      ['2026-11-04', mosqueA],
    ];
    expect(await november(managerA)).toEqual(inA);
    expect(await november(managerB)).toEqual([...inA, ['2026-11-05', mosqueB]]);
    expect(await november(guardian)).toEqual([...inA, ['2026-11-05', mosqueB]]);
    const octoberList = expectStatus(
      await as(teacherB).get(`/students/${studentId}/attendance?month=2026-10`),
      200,
    );
    expect(octoberList.body).toEqual([
      {
        id: expect.any(String),
        sessionId: october.id,
        circleId,
        date: '2026-10-31',
        kind: 'EXTRA',
        studentId,
        mosqueId: mosqueA,
        status: 'PRESENT',
        recordedBy: teacherA,
        recordedAt: WEDNESDAY_LATE.toISOString(),
        updatedAt: WEDNESDAY_LATE.toISOString(),
      },
    ]);
    // Teacher A no longer teaches the student.
    await expectError(
      as(teacherA).get(`/students/${studentId}/attendance?month=2026-11`),
      403,
      'NOT_ALLOWED',
    );
  });

  it("reads yesterday's sheet after the Damascus day rolled over and corrects it", async () => {
    const { circleId, students } = await freshCircle(2);
    const session = await openSession(circleId);
    expectStatus(
      await saveAttendance(session.id, [{ studentId: students[0]?.id, status: 'LATE' }]),
      200,
    );
    clock.set(new Date('2026-11-05T05:00:00Z')); // 08:00 on Thursday in Damascus

    const today = expectStatus(await as(teacherA).get(`/circles/${circleId}/sessions/today`), 200);
    expect(today.body).toMatchObject({ date: '2026-11-05', session: null });
    const sheet = expectStatus(
      await as(teacherA).get(`/circles/${circleId}/sessions/2026-11-04`),
      200,
    );
    expect(sheet.body).toEqual({
      date: '2026-11-04',
      scheduled: true,
      session,
      students: [
        { id: students[0]?.id, fullName: 'Omar', status: 'LATE' },
        { id: students[1]?.id, fullName: 'Omar' },
      ],
    });

    expectStatus(
      await saveAttendance(session.id, [
        { studentId: students[0]?.id, status: 'PRESENT' },
        { studentId: students[1]?.id, status: 'EXCUSED' },
      ]),
      200,
    );
    const corrected = expectStatus(
      await as(managerA).get(`/circles/${circleId}/sessions/2026-11-04`),
      200,
    );
    expect(corrected.body.students).toEqual([
      { id: students[0]?.id, fullName: 'Omar', status: 'PRESENT' },
      { id: students[1]?.id, fullName: 'Omar', status: 'EXCUSED' },
    ]);
    // A date with no session: the roster of that day, nothing recorded.
    const missed = expectStatus(
      await as(teacherA).get(`/circles/${circleId}/sessions/2026-10-28`),
      200,
    );
    expect(missed.body).toEqual({
      date: '2026-10-28',
      scheduled: true,
      session: null,
      students: students.map((s) => ({ id: s.id, fullName: 'Omar' })),
    });
  });

  it("lists a circle's sessions in a range of at most 31 days, oldest first", async () => {
    const { circleId } = await freshCircle(0);
    const wednesday = await openSession(circleId);
    const earlier = await openSession(circleId, { date: '2026-10-28' });
    const sunday = await openSession(circleId, { date: '2026-11-01' });
    const list = (query: string, by = teacherA) =>
      as(by).get(`/circles/${circleId}/sessions?${query}`);

    const r = expectStatus(await list('from=2026-10-28&to=2026-11-04'), 200);
    expect(r.body).toEqual([earlier, sunday, wednesday]);
    const narrow = expectStatus(await list('from=2026-10-29&to=2026-11-03', managerA), 200);
    expect(narrow.body).toEqual([sunday]);
    expectStatus(await list('from=2026-10-05&to=2026-11-04'), 200);

    await expectError(list('from=2026-10-04&to=2026-11-04'), 400, 'INVALID_DATE_RANGE');
    await expectError(list('from=2026-11-04&to=2026-11-03'), 400, 'INVALID_DATE_RANGE');
    await expectError(list('from=2026-02-30&to=2026-03-01'), 400, 'INVALID_DATE');
    await expectError(list('from=2026-11-01'), 400, 'VALIDATION_FAILED');
    await expectError(list('from=1/11/2026&to=2026-11-04'), 400, 'VALIDATION_FAILED');
  });

  it('reads an archived circle for its manager only; refuses outsiders; 404 for an unknown circle', async () => {
    const { circleId } = await freshCircle(0);
    const session = await openSession(circleId);
    const sheetOf = (who: string, id = circleId) =>
      as(who).get(`/circles/${id}/sessions/2026-11-04`);
    const listOf = (who: string, id = circleId) =>
      as(who).get(`/circles/${id}/sessions?from=2026-11-01&to=2026-11-04`);

    for (const who of [teacherA2, teacherB, managerB, admin]) {
      await expectError(sheetOf(who), 403, 'NOT_ALLOWED');
      await expectError(listOf(who), 403, 'NOT_ALLOWED');
    }
    await expectError(sheetOf(managerA, UNKNOWN_ID), 404, 'CIRCLE_NOT_FOUND');
    await expectError(listOf(managerA, UNKNOWN_ID), 404, 'CIRCLE_NOT_FOUND');
    await expectError(sheetOf(managerA, 'not-a-uuid'), 400, 'VALIDATION_FAILED');

    expectStatus(await as(managerA).post(`/circles/${circleId}/archive`), 200);
    expect(expectStatus(await sheetOf(managerA), 200).body.session).toEqual(session);
    expect(expectStatus(await listOf(managerA), 200).body).toEqual([session]);
    await expectError(sheetOf(teacherA), 409, 'CIRCLE_ARCHIVED');
    await expectError(listOf(teacherA), 409, 'CIRCLE_ARCHIVED');
  });
});
