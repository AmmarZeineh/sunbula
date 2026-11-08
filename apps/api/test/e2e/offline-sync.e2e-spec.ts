import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import { NOTIFICATION_OUTBOX } from '../../src/shared/application/notification-outbox.port';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import { RecordingOutbox } from '../support/attendance-fakes';
import { bearer, seedAccount } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { createTestApp, type TestApp } from '../support/test-app';

// Students join on JOINING; "now" is Wednesday 2026-11-04, 13:00 in Damascus (UTC+3).
const JOINING = new Date('2026-10-01T09:00:00Z');
const NOW = new Date('2026-11-04T10:00:00Z');
// A Sunday (the circle's day) ten days before NOW: too old for POST /circles/:id/sessions.
const CLASS_DATE = '2026-10-25';
const IN_CLASS = new Date('2026-10-25T07:00:00Z');
const later = (minutes: number) => new Date(IN_CLASS.getTime() + minutes * 60_000);

interface SheetBody {
  date: string;
  scheduled: boolean;
  session: { id: string; kind: string; date: string; circleId: string } | null;
  students: { id: string; fullName: string; status?: string }[];
}

interface SyncBody extends SheetBody {
  results: { clientRecordId: string; outcome: string; code?: string }[];
}

/** Each record's outcome, `rejected:CODE` for a rejected one. */
const outcomes = (body: unknown) =>
  (body as SyncBody).results.map((r) => (r.code ? `${r.outcome}:${r.code}` : r.outcome));

/** The sheet part of a sync answer (what GET /circles/:id/sessions/:date shows). */
const sheetOf = (body: unknown): SheetBody => {
  const { date, scheduled, session, students } = body as SyncBody;
  return { date, scheduled, session, students };
};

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

const record = (studentId: string, status: string, recordedAt: Date, clientRecordId = newId()) => ({
  clientRecordId,
  studentId,
  status,
  recordedAt: recordedAt.toISOString(),
});

const recitation = (overrides: object = {}) => ({
  idempotencyKey: newId(),
  from: { surah: 78, ayah: 1 },
  to: { surah: 78, ayah: 40 },
  grade: 'VERY_GOOD',
  mistakes: [],
  ...overrides,
});

describe('offline sync', () => {
  let t: TestApp;
  const clock = new FixedClock(JOINING);
  const outbox = new RecordingOutbox();
  let admin: string;
  let manager: string;
  let teacher: string;
  let mosqueId: string;
  let phoneSeq = 0;
  const TEACHER_PHONE = '+963944810002';
  const NEW_TEACHER_PHONE = '+963944810003';

  const newPhone = () => `+96394481${String(++phoneSeq).padStart(4, '0')}`;
  const http = () => request(t.app.getHttpServer());
  const as = (accountId: string) => {
    const auth = async () =>
      bearer(await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(accountId));
    return {
      get: async (path: string) =>
        http()
          .get(`/api/v1${path}`)
          .set(await auth()),
      post: async (path: string, body: object) =>
        http()
          .post(`/api/v1${path}`)
          .set(await auth())
          .send(body),
      put: async (path: string, body: object) =>
        http()
          .put(`/api/v1${path}`)
          .set(await auth())
          .send(body),
    };
  };

  const sync = (by: string, circleId: string, date: string, records: object[]) =>
    as(by).put(`/circles/${circleId}/sessions/${date}/attendance`, { records });

  /** A new Sunday circle taught by `teacher`, whose `count` students joined on JOINING. */
  async function freshCircle(count = 2, inMosque = mosqueId) {
    clock.set(JOINING);
    const created = expectStatus(
      await as(manager).post(`/mosques/${inMosque}/circles`, {
        name: 'Circle',
        teacherPhone: TEACHER_PHONE,
        teacherName: 'Teacher',
        scheduleDays: [0],
      }),
      201,
    );
    const circleId = (created.body as { circle: { id: string } }).circle.id;
    const students: string[] = [];
    for (let i = 0; i < count; i++) {
      const r = expectStatus(
        await as(teacher).post(`/circles/${circleId}/students`, {
          fullName: 'Omar',
          gender: 'MALE',
          guardians: [{ phone: newPhone(), name: 'Guardian' }],
        }),
        201,
      );
      students.push((r.body as { student: { id: string } }).student.id);
    }
    clock.set(NOW);
    return { circleId, students };
  }

  const absencesOf = (studentId: string) =>
    outbox.events.filter((e) => e.type === 'ABSENCE_RECORDED' && e.payload.studentId === studentId);

  beforeAll(async () => {
    t = await createTestApp({
      overrides: [
        { provide: CLOCK, useValue: clock },
        { provide: NOTIFICATION_OUTBOX, useValue: outbox },
      ],
    });
    admin = (await seedAccount(t, '+963944810000', { isPlatformAdmin: true })).accountId;
    manager = (await seedAccount(t, '+963944810001')).accountId;
    teacher = (await seedAccount(t, TEACHER_PHONE)).accountId;
    const r = expectStatus(
      await as(admin).post('/admin/mosques', {
        name: 'Mosque',
        managerPhone: '+963944810001',
        managerName: 'Manager',
      }),
      201,
    );
    mosqueId = (r.body as { mosque: { id: string } }).mosque.id;
  });
  afterAll(async () => {
    await t.close();
  });
  beforeEach(() => {
    outbox.events.length = 0;
  });

  it('a 10-day-old class syncs: opens its session, one ABSENCE_RECORDED per absent student, retries change nothing', async () => {
    const { circleId, students } = await freshCircle(3);
    const [first = '', second = '', third = ''] = students;
    const body = [
      record(first, 'ABSENT', IN_CLASS),
      record(second, 'ABSENT', later(1)),
      record(third, 'PRESENT', later(2)),
    ];

    const r = expectStatus(await sync(teacher, circleId, CLASS_DATE, body), 200);
    expect(outcomes(r.body)).toEqual(['applied', 'applied', 'applied']);
    const sheet = sheetOf(r.body);
    expect(sheet).toMatchObject({
      date: CLASS_DATE,
      scheduled: true,
      session: { circleId, date: CLASS_DATE, kind: 'SCHEDULED' },
      students: [
        { id: first, fullName: 'Omar', status: 'ABSENT' },
        { id: second, fullName: 'Omar', status: 'ABSENT' },
        { id: third, fullName: 'Omar', status: 'PRESENT' },
      ],
    });
    const stored = await t.prisma.attendanceRecord.findFirstOrThrow({
      where: { studentId: first },
    });
    expect(stored).toMatchObject({
      recordedBy: teacher,
      recordedAt: IN_CLASS,
      updatedAt: NOW,
      clientRecordId: body[0]?.clientRecordId,
    });
    expect(absencesOf(first)).toHaveLength(1);
    expect(absencesOf(second)).toHaveLength(1);
    expect(outbox.events).toHaveLength(2);

    // The phone, killed before it saw the answer, sends the same queue again.
    const retried = expectStatus(await sync(teacher, circleId, CLASS_DATE, body), 200);
    expect(outcomes(retried.body)).toEqual(['unchanged', 'unchanged', 'unchanged']);
    expect(sheetOf(retried.body)).toEqual(sheet);
    expect(outbox.events).toHaveLength(2);
    const recordIds = (
      await t.prisma.attendanceRecord.findMany({ where: { sessionId: sheet.session?.id } })
    ).map((row) => row.id);
    expect(await t.prisma.revision.count({ where: { entityId: { in: recordIds } } })).toBe(0);
    // The GET sheet agrees, and the live endpoint keeps its 7-day rule.
    expect(
      expectStatus(await as(teacher).get(`/circles/${circleId}/sessions/${CLASS_DATE}`), 200).body,
    ).toEqual(sheet);
    await expectError(
      as(teacher).post(`/circles/${circleId}/sessions`, { date: CLASS_DATE }),
      400,
      'SESSION_DATE_OUT_OF_RANGE',
    );
  });

  describe.each([
    ['manager first', true],
    ['teacher first', false],
  ])('teacher and manager record the same class offline (%s)', (_order, managerFirst) => {
    it("one session; the teacher's attendance wins; both recitations are kept", async () => {
      const { circleId, students } = await freshCircle(1);
      const [student = ''] = students;
      const fromManager = () =>
        sync(manager, circleId, CLASS_DATE, [record(student, 'PRESENT', later(5))]);
      const fromTeacher = () =>
        sync(teacher, circleId, CLASS_DATE, [record(student, 'ABSENT', IN_CLASS)]);

      // The first phone gets a network an hour after class; the other one ten days later.
      clock.set(later(60));
      expectStatus(await (managerFirst ? fromManager() : fromTeacher()), 200);
      clock.set(NOW);
      const r = expectStatus(await (managerFirst ? fromTeacher() : fromManager()), 200);

      expect((r.body as SheetBody).students).toEqual([
        { id: student, fullName: 'Omar', status: 'ABSENT' },
      ]);
      expect(await t.prisma.session.count({ where: { circleId } })).toBe(1);
      expect(
        await t.prisma.attendanceRecord.findFirstOrThrow({ where: { studentId: student } }),
      ).toMatchObject({ status: 'ABSENT', recordedBy: teacher, recordedAt: IN_CLASS });
      expect(absencesOf(student)).toHaveLength(1);

      const late = { sessionDate: CLASS_DATE };
      expectStatus(
        await as(teacher).post(
          `/students/${student}/recitations`,
          recitation({ ...late, recordedAt: later(20).toISOString() }),
        ),
        201,
      );
      expectStatus(
        await as(manager).post(
          `/students/${student}/recitations`,
          recitation({ ...late, recordedAt: later(25).toISOString() }),
        ),
        201,
      );
      const kept = await t.prisma.recitation.findMany({ where: { studentId: student } });
      expect(kept.map((row) => row.recordedBy).sort()).toEqual([manager, teacher].sort());
      expect(new Set(kept.map((row) => row.sessionId))).toEqual(
        new Set([(r.body as SheetBody).session?.id]),
      );
      expect(outbox.events.filter((e) => e.type === 'RECITATION_RECORDED')).toHaveLength(2);
    });
  });

  it("a manager correction after the teacher's sync stands, and the teacher's retry does not undo it", async () => {
    const { circleId, students } = await freshCircle(1);
    const [student = ''] = students;
    const teachers = [record(student, 'ABSENT', IN_CLASS)];
    const synced = expectStatus(await sync(teacher, circleId, CLASS_DATE, teachers), 200);
    const sessionId = (synced.body as SheetBody).session?.id ?? '';

    expectStatus(
      await as(manager).put(`/sessions/${sessionId}/attendance`, {
        records: [{ studentId: student, status: 'EXCUSED' }],
      }),
      200,
    );
    const retried = expectStatus(await sync(teacher, circleId, CLASS_DATE, teachers), 200);

    expect((retried.body as SheetBody).students[0]?.status).toBe('EXCUSED');
    expect(absencesOf(student)).toHaveLength(1);
  });

  it('the teacher is replaced between recording and sync: their class is accepted, later records are rejected', async () => {
    const { circleId, students } = await freshCircle(1);
    const [student = ''] = students;
    const handover = later(120);
    clock.set(handover);
    expectStatus(
      await as(manager).put(`/circles/${circleId}/teacher`, {
        teacherPhone: NEW_TEACHER_PHONE,
        teacherName: 'New teacher',
      }),
      200,
    );
    clock.set(NOW);

    const r = expectStatus(
      await sync(teacher, circleId, CLASS_DATE, [record(student, 'LATE', IN_CLASS)]),
      200,
    );
    expect((r.body as SheetBody).students[0]?.status).toBe('LATE');
    const afterHandover = expectStatus(
      await sync(teacher, circleId, CLASS_DATE, [record(student, 'PRESENT', later(121))]),
      200,
    );
    expect(outcomes(afterHandover.body)).toEqual(['rejected:NOT_ALLOWED']);
    expectStatus(
      await as(teacher).post(
        `/students/${student}/recitations`,
        recitation({ sessionDate: CLASS_DATE, recordedAt: later(30).toISOString() }),
      ),
      201,
    );

    const newTeacher = await t.prisma.account.findUniqueOrThrow({
      where: { phone: NEW_TEACHER_PHONE },
    });
    const history = await t.prisma.circleTeacherAssignment.findMany({
      where: { circleId },
      orderBy: { startedAt: 'asc' },
    });
    expect(history).toEqual([
      expect.objectContaining({ accountId: teacher, startedAt: JOINING, endedAt: handover }),
      expect.objectContaining({ accountId: newTeacher.id, startedAt: handover, endedAt: null }),
    ]);
  });

  it('a mixed batch applies every valid record and rejects only the others, each with its code', async () => {
    const { circleId, students } = await freshCircle(3);
    const [student = '', other = '', third = ''] = students;
    const mixed = expectStatus(
      await sync(teacher, circleId, CLASS_DATE, [
        record(student, 'ABSENT', IN_CLASS),
        record(newId(), 'PRESENT', IN_CLASS),
        record(other, 'PRESENT', new Date(NOW.getTime() + 6 * 60_000)),
        record(third, 'PRESENT', new Date('2026-10-24T20:59:00Z')),
      ]),
      200,
    );
    expect(outcomes(mixed.body)).toEqual([
      'applied',
      'rejected:STUDENT_NOT_IN_CIRCLE',
      'rejected:RECORDED_AT_IN_FUTURE',
      'rejected:RECORDED_AT_BEFORE_DATE',
    ]);
    expect(absencesOf(student)).toHaveLength(1);
    // A record made on a later day (the class entered the day after) still syncs.
    const nextDay = expectStatus(
      await sync(teacher, circleId, CLASS_DATE, [
        record(other, 'LATE', new Date('2026-10-26T08:00:00Z')),
      ]),
      200,
    );
    expect(outcomes(nextDay.body)).toEqual(['applied']);
  });

  it('refuses a whole request only for the date, the body or the actor', async () => {
    const { circleId, students } = await freshCircle(1);
    const [student = ''] = students;
    await expectError(
      sync(teacher, circleId, '2026-11-05', [record(student, 'PRESENT', NOW)]),
      400,
      'SESSION_DATE_IN_FUTURE',
    );
    const twice = newId();
    await expectError(
      sync(teacher, circleId, CLASS_DATE, [
        record(student, 'PRESENT', IN_CLASS, twice),
        record(student, 'LATE', IN_CLASS, twice),
      ]),
      400,
      'VALIDATION_FAILED',
    );
    await expectError(sync(teacher, circleId, CLASS_DATE, []), 400, 'VALIDATION_FAILED');
    const outsider = (await seedAccount(t, newPhone())).accountId;
    await expectError(
      sync(outsider, circleId, CLASS_DATE, [record(student, 'PRESENT', IN_CLASS)]),
      403,
      'NOT_ALLOWED',
    );
    await expectError(
      as(teacher).post(
        `/students/${student}/recitations`,
        recitation({
          sessionId: newId(),
          sessionDate: CLASS_DATE,
          recordedAt: IN_CLASS.toISOString(),
        }),
      ),
      400,
      'SESSION_REF_CONFLICT',
    );
    expect(await t.prisma.session.count({ where: { circleId } })).toBe(0);
  });

  it('retries replay after the circle was archived and the mosque deactivated; new records are refused', async () => {
    // A mosque of its own, since it gets deactivated.
    const created = expectStatus(
      await as(admin).post('/admin/mosques', {
        name: 'Closing',
        managerPhone: '+963944810001',
        managerName: 'Manager',
      }),
      201,
    );
    const closing = (created.body as { mosque: { id: string } }).mosque.id;
    const { circleId, students } = await freshCircle(1, closing);
    const [student = ''] = students;
    const attendance = [record(student, 'ABSENT', IN_CLASS)];
    const lesson = recitation({ sessionDate: CLASS_DATE, recordedAt: later(10).toISOString() });
    expectStatus(await sync(teacher, circleId, CLASS_DATE, attendance), 200);
    const first = expectStatus(
      await as(teacher).post(`/students/${student}/recitations`, lesson),
      201,
    );

    // The student leaves, the circle is archived, the mosque is closed.
    expectStatus(await as(manager).post(`/students/${student}/deactivate`, {}), 200);
    expectStatus(await as(manager).post(`/circles/${circleId}/archive`, {}), 200);
    expectStatus(await as(admin).post(`/admin/mosques/${closing}/deactivate`, {}), 200);

    const retried = expectStatus(await sync(teacher, circleId, CLASS_DATE, attendance), 200);
    expect(outcomes(retried.body)).toEqual(['unchanged']);
    const again = expectStatus(
      await as(teacher).post(`/students/${student}/recitations`, lesson),
      200,
    );
    expect((again.body as { id: string }).id).toBe((first.body as { id: string }).id);
    await expectError(
      sync(teacher, circleId, CLASS_DATE, [record(student, 'PRESENT', later(1))]),
      409,
      'CIRCLE_ARCHIVED',
    );
  });
});
