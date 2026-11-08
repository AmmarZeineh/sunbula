import { Client } from 'pg';
import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import {
  IdempotencyKeyTakenError,
  RECITATION_REPOSITORY,
  type RecitationRepository,
} from '../../src/modules/recitation/application/recitation.repository.port';
import { Recitation } from '../../src/modules/recitation/domain/recitation';
import { submissionFingerprint } from '../../src/modules/recitation/domain/submission-fingerprint';
import { NOTIFICATION_OUTBOX } from '../../src/shared/application/notification-outbox.port';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import { RecordingOutbox } from '../support/attendance-fakes';
import { seedAccount, bearer } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { sharedMushafIndex } from '../support/mushaf';
import { createTestApp, type TestApp } from '../support/test-app';

// Wednesday 2026-11-04, 13:00 in Damascus.
const WEDNESDAY = new Date('2026-11-04T10:00:00Z');
const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';
const NABA = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
const MISTAKES = [
  { surah: 78, ayah: 2, word: 1, type: 'FORGOT' },
  { surah: 78, ayah: 10, word: 3, type: 'TAJWEED' },
];

interface RecitationBody {
  id: string;
  studentId: string;
  circleId: string;
  mosqueId: string;
  sessionId: string | null;
  from: { surah: number; ayah: number };
  to: { surah: number; ayah: number };
  grade: string;
  note: string | null;
  mistakes: { surah: number; ayah: number; word: number; type: string }[];
  pages: number[];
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

function submission(overrides: object = {}) {
  return {
    idempotencyKey: newId(),
    ...NABA,
    grade: 'VERY_GOOD',
    note: 'Good effort',
    mistakes: MISTAKES,
    ...overrides,
  };
}

/** Resolves once some query of the database waits for a lock (the request's insert). */
async function waitForBlockedQuery(observer: Client): Promise<void> {
  for (let attempt = 0; attempt < 200; attempt++) {
    const { rows } = await observer.query<{ waiting: string }>(
      `SELECT count(*) AS waiting FROM pg_stat_activity
        WHERE datname = current_database() AND wait_event_type = 'Lock'`,
    );
    if (Number(rows[0]?.waiting) > 0) return;
    await new Promise((resolve) => setTimeout(resolve, 25));
  }
  throw new Error('the request never blocked on the idempotency key');
}

describe('recitations', () => {
  let t: TestApp;
  const clock = new FixedClock(WEDNESDAY);
  const outbox = new RecordingOutbox();
  let admin: string;
  let managerA: string;
  let managerB: string;
  let teacherA: string;
  let teacherA2: string;
  let teacherB: string;
  let mosqueA: string;
  let mosqueB: string;
  let circleA: string;
  let circleA2: string;
  let circleB: string;
  let phoneSeq = 0;

  const newPhone = () => `+96394491${String(++phoneSeq).padStart(4, '0')}`;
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

  /** A student of circle A with one new guardian (no password: requests are signed directly). */
  async function addStudent(circleId = circleA, by = teacherA) {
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

  const submit = (studentId: string, body: object, by = teacherA) =>
    as(by).post(`/students/${studentId}/recitations`, body);

  async function recorded(studentId: string, body: object = submission(), by = teacherA) {
    return expectStatus(await submit(studentId, body, by), 201).body as RecitationBody;
  }

  /** Mosque A's manager releases the student and mosque B's manager places them in circle B. */
  async function transferToB(student: { id: string; guardian: string }) {
    const code = expectStatus(
      await as(managerA).post(`/students/${student.id}/transfer-codes`),
      201,
    );
    expectStatus(
      await as(managerB).post(`/mosques/${mosqueB}/transfers`, {
        code: code.body.code,
        circleId: circleB,
      }),
      201,
    );
  }

  beforeAll(async () => {
    t = await createTestApp({
      overrides: [
        { provide: CLOCK, useValue: clock },
        { provide: NOTIFICATION_OUTBOX, useValue: outbox },
      ],
    });
    admin = (await seedAccount(t, '+963944810000', { isPlatformAdmin: true })).accountId;
    managerA = (await seedAccount(t, '+963944810001')).accountId;
    managerB = (await seedAccount(t, '+963944810002')).accountId;
    teacherA = (await seedAccount(t, '+963944810003')).accountId;
    teacherA2 = (await seedAccount(t, '+963944810004')).accountId;
    teacherB = (await seedAccount(t, '+963944810005')).accountId;
    const createMosque = async (name: string, managerPhone: string) => {
      const r = expectStatus(
        await as(admin).post('/admin/mosques', { name, managerPhone, managerName: 'Manager' }),
        201,
      );
      return (r.body as { mosque: { id: string } }).mosque.id;
    };
    mosqueA = await createMosque('Mosque A', '+963944810001');
    mosqueB = await createMosque('Mosque B', '+963944810002');
    circleA = await createCircle(managerA, mosqueA, '+963944810003');
    circleA2 = await createCircle(managerA, mosqueA, '+963944810004');
    circleB = await createCircle(managerB, mosqueB, '+963944810005');
  });
  afterAll(async () => {
    await t.close();
  });
  beforeEach(() => {
    clock.set(WEDNESDAY);
    outbox.events.length = 0;
  });

  it('records a recitation: 201 with mistakes and pages, one RECITATION_RECORDED event', async () => {
    const student = await addStudent();
    const body = submission();
    const recitation = await recorded(student.id, body);
    expect(recitation).toEqual({
      id: expect.any(String),
      studentId: student.id,
      circleId: circleA,
      mosqueId: mosqueA,
      sessionId: null,
      ...NABA,
      grade: 'VERY_GOOD',
      note: 'Good effort',
      mistakes: MISTAKES,
      pages: [582, 583],
      recordedBy: teacherA,
      recordedAt: WEDNESDAY.toISOString(),
      updatedAt: WEDNESDAY.toISOString(),
    });
    const row = await t.prisma.recitation.findUniqueOrThrow({
      where: { id: recitation.id },
      include: { mistakes: true },
    });
    expect(row).toMatchObject({
      idempotencyKey: body.idempotencyKey,
      fromGlobal: 5673,
      toGlobal: 5712,
    });
    expect(row.mistakes).toHaveLength(2);
    expect(outbox.events).toEqual([
      {
        type: 'RECITATION_RECORDED',
        payload: {
          recitationId: recitation.id,
          studentId: student.id,
          circleId: circleA,
          from: NABA.from,
          to: NABA.to,
          grade: 'VERY_GOOD',
          date: '2026-11-04',
        },
      },
    ]);
  });

  it('same idempotencyKey twice → one row, one outbox event, second call 200 with same id', async () => {
    const student = await addStudent();
    const body = submission();
    const first = await recorded(student.id, body);
    const retry = expectStatus(await submit(student.id, body), 200);
    expect(retry.body).toEqual(first);
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(1);
    expect(outbox.events).toHaveLength(1);
  });

  it('a retry of the original after a correction → 200 same id; the corrected content → 409', async () => {
    const student = await addStudent();
    const body = submission();
    const first = await recorded(student.id, body);
    const corrected = { ...NABA, grade: 'REPEAT', mistakes: [] };
    expectStatus(await as(teacherA).put(`/recitations/${first.id}`, corrected), 200);
    outbox.events.length = 0;

    const retry = expectStatus(await submit(student.id, body), 200);
    expect(retry.body).toMatchObject({ id: first.id, grade: 'REPEAT', mistakes: [], note: null });
    await expectError(
      submit(student.id, { ...corrected, idempotencyKey: body.idempotencyKey }),
      409,
      'IDEMPOTENCY_KEY_REUSED',
    );
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(1);
    expect(outbox.events).toEqual([]);
  });

  it('a concurrent double submit → one 201 and one 200 with the same id, one row, one event', async () => {
    const student = await addStudent();
    const body = submission();
    const responses = await Promise.all([submit(student.id, body), submit(student.id, body)]);
    expect(responses.map((r) => r.status).sort()).toEqual([200, 201]);
    expect(responses[0]?.body.id).toBe(responses[1]?.body.id);
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(1);
    expect(outbox.events).toHaveLength(1);
  });

  it('the same key with other content or for another student → 409 IDEMPOTENCY_KEY_REUSED', async () => {
    const student = await addStudent();
    const sibling = await addStudent();
    const body = submission();
    await recorded(student.id, body);
    await expectError(
      submit(student.id, { ...body, grade: 'GOOD' }),
      409,
      'IDEMPOTENCY_KEY_REUSED',
    );
    await expectError(submit(sibling.id, body), 409, 'IDEMPOTENCY_KEY_REUSED');
    expect(
      await t.prisma.recitation.count({ where: { idempotencyKey: body.idempotencyKey } }),
    ).toBe(1);
    expect(outbox.events).toHaveLength(1);
  });

  it('one key raced for two students → one 201 and one 409, one row, one event', async () => {
    const student = await addStudent();
    const sibling = await addStudent();
    const body = submission();
    const responses = await Promise.all([submit(student.id, body), submit(sibling.id, body)]);
    expect(responses.map((r) => r.status).sort()).toEqual([201, 409]);
    expect(responses.find((r) => r.status === 409)?.body.error.code).toBe('IDEMPOTENCY_KEY_REUSED');
    expect(
      await t.prisma.recitation.count({ where: { idempotencyKey: body.idempotencyKey } }),
    ).toBe(1);
    expect(outbox.events).toHaveLength(1);
  });

  /**
   * Runs `send` while another transaction holds an uncommitted recitation with the key for
   * `ownerId`, waits until the request blocks on it, then commits the rival. Returns the
   * rival's id and the request's response.
   */
  async function againstUncommittedRival(
    ownerId: string,
    idempotencyKey: string,
    send: () => Promise<request.Response>,
  ) {
    const rivalId = newId();
    // The rival's content is NABA, VERY_GOOD, no note, no mistakes.
    const submissionHash = submissionFingerprint({
      studentId: ownerId,
      sessionId: null,
      range: NABA,
      grade: 'VERY_GOOD',
      note: null,
      mistakes: [],
    });
    const rival = new Client({ connectionString: process.env['DATABASE_URL'] });
    await rival.connect();
    try {
      await rival.query('BEGIN');
      await rival.query(
        `INSERT INTO "Recitation" ("id", "idempotencyKey", "submissionHash", "studentId",
           "circleId", "mosqueId", "recordedBy", "recordedAt", "updatedAt", "fromSurah",
           "fromAyah", "toSurah", "toAyah", "fromGlobal", "toGlobal", "grade")
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $8, 78, 1, 78, 40, 5673, 5712, 'VERY_GOOD')`,
        [rivalId, idempotencyKey, submissionHash, ownerId, circleA, mosqueA, teacherA, WEDNESDAY],
      );
      const pending = send();
      await waitForBlockedQuery(rival);
      await rival.query('COMMIT');
      return { rivalId, response: await pending };
    } finally {
      await rival.end();
    }
  }

  it('a retry racing the uncommitted original waits for it and answers 200 with it', async () => {
    const student = await addStudent();
    const body = submission({ mistakes: [], note: undefined });
    // The rival's row references the student (FOR KEY SHARE), so the request's student lock
    // waits until the rival commits, then the lookup finds the original.
    const { rivalId, response } = await againstUncommittedRival(
      student.id,
      body.idempotencyKey,
      () => submit(student.id, body),
    );
    expect(expectStatus(response, 200).body.id).toBe(rivalId);
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(1);
    expect(outbox.events).toEqual([]);
  });

  it('losing the key on the unique index rolls back and answers from the winner → 409', async () => {
    const student = await addStudent();
    const sibling = await addStudent();
    const body = submission({ mistakes: [], note: undefined });
    // The rival holds the sibling's row lock only: the request's lookup misses the key, its
    // insert waits on the unique index and fails once the rival commits.
    const { response } = await againstUncommittedRival(sibling.id, body.idempotencyKey, () =>
      submit(student.id, body),
    );
    expect({ status: response.status, code: response.body?.error?.code }).toEqual({
      status: 409,
      code: 'IDEMPOTENCY_KEY_REUSED',
    });
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(0);
    expect(await t.prisma.mistake.count({ where: { recitation: { studentId: student.id } } })).toBe(
      0,
    );
    expect(outbox.events).toEqual([]);
  });

  it('the repository reports a taken idempotency key as IdempotencyKeyTakenError', async () => {
    const student = await addStudent();
    const repository = t.app.get<RecitationRepository>(RECITATION_REPOSITORY);
    const make = () =>
      Recitation.create(
        {
          idempotencyKey: '019a5000-0000-7000-8000-00000000abcd',
          studentId: student.id,
          circleId: circleA,
          mosqueId: mosqueA,
          sessionId: null,
          recordedBy: teacherA,
          range: NABA,
          grade: 'GOOD',
          mistakes: [],
        },
        sharedMushafIndex(),
        clock,
      );
    await repository.insert(make());
    await expect(repository.insert(make())).rejects.toBeInstanceOf(IdempotencyKeyTakenError);
  });

  it.each([
    [
      '78:10 → 78:1',
      { from: { surah: 78, ayah: 10 }, to: { surah: 78, ayah: 1 } },
      'INVALID_RANGE',
    ],
    ['2:287', { from: { surah: 2, ayah: 280 }, to: { surah: 2, ayah: 287 } }, 'INVALID_AYAH'],
    ['ayah 0', { from: { surah: 2, ayah: 0 }, to: { surah: 2, ayah: 5 } }, 'INVALID_AYAH'],
    [
      '79:1:1 outside 78:1–78:40',
      { mistakes: [{ ...MISTAKES[0], surah: 79, ayah: 1 }] },
      'MISTAKE_OUTSIDE_RANGE',
    ],
    ['word 3 of 78:1', { mistakes: [{ ...MISTAKES[0], ayah: 1, word: 3 }] }, 'INVALID_WORD'],
    [
      'two mistakes on 78:2:1',
      { mistakes: [MISTAKES[0], { ...MISTAKES[0], type: 'PROMPTED' }] },
      'DUPLICATE_MISTAKE',
    ],
    ['a 1001-character note', { note: 'x'.repeat(1001) }, 'VALIDATION_FAILED'],
  ])('rejects %s with 400 %s and stores nothing', async (_name, overrides, code) => {
    const student = await addStudent();
    await expectError(submit(student.id, submission(overrides)), 400, code);
    expect(await t.prisma.recitation.count({ where: { studentId: student.id } })).toBe(0);
    expect(outbox.events).toEqual([]);
  });

  it('accepts a range crossing surahs 113:1 → 114:6', async () => {
    const student = await addStudent();
    const recitation = await recorded(
      student.id,
      submission({ from: { surah: 113, ayah: 1 }, to: { surah: 114, ayah: 6 }, mistakes: [] }),
    );
    expect(recitation.pages).toEqual([604]);
    const row = await t.prisma.recitation.findUniqueOrThrow({ where: { id: recitation.id } });
    expect(row).toMatchObject({ fromGlobal: 6226, toGlobal: 6236 });
  });

  it("keeps a session of the student's circle; another circle's → 400 SESSION_NOT_IN_CIRCLE", async () => {
    const student = await addStudent();
    const own = expectStatus(await as(teacherA).post(`/circles/${circleA}/sessions`), 201);
    const other = expectStatus(await as(teacherA2).post(`/circles/${circleA2}/sessions`), 201);
    await expectError(
      submit(student.id, submission({ sessionId: other.body.id })),
      400,
      'SESSION_NOT_IN_CIRCLE',
    );
    await expectError(
      submit(student.id, submission({ sessionId: UNKNOWN_ID })),
      400,
      'SESSION_NOT_IN_CIRCLE',
    );
    const recitation = await recorded(student.id, submission({ sessionId: own.body.id }));
    expect(recitation.sessionId).toBe(own.body.id);
  });

  it("refuses another circle's teacher, another mosque and a deactivated student", async () => {
    const student = await addStudent();
    await expectError(submit(student.id, submission(), teacherA2), 403, 'NOT_ALLOWED');
    await expectError(submit(student.id, submission(), managerB), 403, 'NOT_ALLOWED');
    await expectError(submit(student.id, submission(), student.guardian), 403, 'NOT_ALLOWED');
    await expectError(submit(UNKNOWN_ID, submission()), 404, 'STUDENT_NOT_FOUND');
    await recorded(student.id, submission(), managerA);
    expectStatus(await as(managerA).post(`/students/${student.id}/deactivate`), 200);
    await expectError(submit(student.id, submission(), managerA), 409, 'STUDENT_INACTIVE');
  });

  it('guardian of another child → 403 on GET; own guardian sees it with pages', async () => {
    const student = await addStudent();
    const other = await addStudent();
    const recitation = await recorded(student.id);
    const shown = expectStatus(
      await as(student.guardian).get(`/recitations/${recitation.id}`),
      200,
    );
    expect(shown.body).toEqual(recitation);
    await expectError(as(other.guardian).get(`/recitations/${recitation.id}`), 403, 'NOT_ALLOWED');
    await expectError(as(teacherB).get(`/recitations/${recitation.id}`), 403, 'NOT_ALLOWED');
    await expectError(
      as(student.guardian).get(`/recitations/${UNKNOWN_ID}`),
      404,
      'RECITATION_NOT_FOUND',
    );
    await expectError(
      as(student.guardian).get('/recitations/not-a-uuid'),
      400,
      'VALIDATION_FAILED',
    );
  });

  it('old mosque manager after transfer: 200 on old recitation, 403 on new one', async () => {
    const student = await addStudent();
    const old = await recorded(student.id);
    clock.set(new Date('2026-11-05T09:00:00Z'));
    await transferToB(student);
    const fresh = await recorded(student.id, submission(), teacherB);
    expect(fresh).toMatchObject({ mosqueId: mosqueB, circleId: circleB });

    expectStatus(await as(managerA).get(`/recitations/${old.id}`), 200);
    await expectError(as(managerA).get(`/recitations/${fresh.id}`), 403, 'NOT_ALLOWED');
    // Mosque B sees the whole history; mosque A only its own recitations in the list.
    expectStatus(await as(managerB).get(`/recitations/${old.id}`), 200);
    const listedForA = expectStatus(
      await as(managerA).get(`/students/${student.id}/recitations`),
      200,
    );
    expect(listedForA.body.items.map((r: RecitationBody) => r.id)).toEqual([old.id]);
    const listedForB = expectStatus(
      await as(teacherB).get(`/students/${student.id}/recitations`),
      200,
    );
    expect(listedForB.body.items.map((r: RecitationBody) => r.id)).toEqual([fresh.id, old.id]);
    // The old teacher can no longer record for the student.
    await expectError(submit(student.id, submission()), 403, 'NOT_ALLOWED');
  });

  it('teacher corrects within 24h → 200 + revision; after 24h → 403 EDIT_WINDOW_CLOSED', async () => {
    const student = await addStudent();
    const recitation = await recorded(student.id);
    const correction = {
      from: { surah: 78, ayah: 1 },
      to: { surah: 78, ayah: 30 },
      grade: 'REPEAT',
      mistakes: [{ surah: 78, ayah: 30, word: 1, type: 'HESITATION' }],
    };
    clock.set(new Date(WEDNESDAY.getTime() + 24 * 3_600_000));
    const corrected = expectStatus(
      await as(teacherA).put(`/recitations/${recitation.id}`, correction),
      200,
    );
    expect(corrected.body).toEqual({
      ...recitation,
      ...correction,
      note: null,
      pages: [582],
      updatedAt: clock.now().toISOString(),
    });
    const revisions = await t.prisma.revision.findMany({ where: { entityId: recitation.id } });
    expect(revisions).toEqual([
      expect.objectContaining({
        entityType: 'RECITATION',
        editedBy: teacherA,
        before: {
          ...NABA,
          grade: 'VERY_GOOD',
          note: 'Good effort',
          mistakes: MISTAKES,
        },
        after: { ...correction, note: null },
      }),
    ]);
    expect(
      await t.prisma.mistake.findMany({
        where: { recitationId: recitation.id },
        select: { surah: true, ayah: true, word: true, type: true },
      }),
    ).toEqual(correction.mistakes);

    clock.set(new Date(WEDNESDAY.getTime() + 24 * 3_600_000 + 60_000));
    await expectError(
      as(teacherA).put(`/recitations/${recitation.id}`, { ...correction, grade: 'GOOD' }),
      403,
      'EDIT_WINDOW_CLOSED',
    );
    expectStatus(
      await as(managerA).put(`/recitations/${recitation.id}`, { ...correction, grade: 'GOOD' }),
      200,
    );
    await expectError(
      as(student.guardian).put(`/recitations/${recitation.id}`, correction),
      403,
      'NOT_ALLOWED',
    );
    await expectError(
      as(managerA).put(`/recitations/${UNKNOWN_ID}`, correction),
      404,
      'RECITATION_NOT_FOUND',
    );
    expect(await t.prisma.revision.count({ where: { entityId: recitation.id } })).toBe(2);
  });

  it('correction does not enqueue a notification', async () => {
    const student = await addStudent();
    const recitation = await recorded(student.id);
    outbox.events.length = 0;
    expectStatus(
      await as(teacherA).put(`/recitations/${recitation.id}`, {
        ...NABA,
        grade: 'EXCELLENT',
        mistakes: [],
      }),
      200,
    );
    expect(outbox.events).toEqual([]);
  });

  it('validates corrections like new recitations', async () => {
    const student = await addStudent();
    const recitation = await recorded(student.id);
    await expectError(
      as(teacherA).put(`/recitations/${recitation.id}`, {
        from: { surah: 78, ayah: 1 },
        to: { surah: 78, ayah: 20 },
        grade: 'GOOD',
        mistakes: [{ surah: 78, ayah: 21, word: 1, type: 'FORGOT' }],
      }),
      400,
      'MISTAKE_OUTSIDE_RANGE',
    );
    expectStatus(await as(teacherA).get(`/recitations/${recitation.id}`), 200);
    expect(await t.prisma.mistake.count({ where: { recitationId: recitation.id } })).toBe(2);
  });

  it('lists newest first in pages with an opaque cursor', async () => {
    const student = await addStudent();
    const ids: string[] = [];
    for (let i = 0; i < 5; i++) {
      // Pairs share recordedAt, so the id orders them.
      clock.set(new Date(WEDNESDAY.getTime() + Math.floor(i / 2) * 60_000));
      ids.push((await recorded(student.id)).id);
    }
    const newest = [...ids].reverse();
    const path = `/students/${student.id}/recitations`;
    const first = expectStatus(await as(student.guardian).get(`${path}?limit=2`), 200);
    expect(first.body.items.map((r: RecitationBody) => r.id)).toEqual(newest.slice(0, 2));
    expect(first.body.items[0].pages).toEqual([582, 583]);
    const second = expectStatus(
      await as(student.guardian).get(`${path}?limit=2&cursor=${first.body.nextCursor}`),
      200,
    );
    expect(second.body.items.map((r: RecitationBody) => r.id)).toEqual(newest.slice(2, 4));
    const third = expectStatus(
      await as(student.guardian).get(`${path}?limit=2&cursor=${second.body.nextCursor}`),
      200,
    );
    expect(third.body).toEqual({
      items: [expect.objectContaining({ id: newest[4] })],
      nextCursor: null,
    });

    const all = expectStatus(await as(student.guardian).get(path), 200);
    expect(all.body.items).toHaveLength(5);
    expect(all.body.nextCursor).toBeNull();

    await expectError(as(student.guardian).get(`${path}?limit=51`), 400, 'VALIDATION_FAILED');
    await expectError(as(student.guardian).get(`${path}?cursor=garbage`), 400, 'INVALID_CURSOR');
    const stranger = await addStudent();
    await expectError(as(stranger.guardian).get(path), 403, 'NOT_ALLOWED');
    await expectError(
      as(student.guardian).get(`/students/${UNKNOWN_ID}/recitations`),
      404,
      'STUDENT_NOT_FOUND',
    );
  });
});
