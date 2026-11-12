import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import type { AyahRange } from '../../src/modules/quran';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import type { AttendanceStatus, Grade } from '../../src/shared/domain/labels.ar';
import { bearer, seedAccount } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { sharedMushafIndex } from '../support/mushaf';
import { createTestApp, type TestApp } from '../support/test-app';

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';
/** Friday 2026-11-20, 12:00 in Damascus. */
const NOW = new Date('2026-11-20T09:00:00Z');
const LONG_AGO = new Date('2026-01-01T08:00:00Z');
const NABA: AyahRange = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
const FATIHA: AyahRange = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };

/** Fails with the response body, which says why, when the status is not the expected one. */
function expectStatus(r: request.Response, status: number): request.Response {
  if (r.status !== status) {
    throw new Error(`expected ${status}, got ${r.status}: ${JSON.stringify(r.body)}`);
  }
  return r;
}

describe('dashboard', () => {
  const mushaf = sharedMushafIndex();
  let t: TestApp;
  let manager: string;
  let otherManager: string;
  let teacher: string;
  let mosque: string;
  let otherMosque: string;
  let circle: string;
  let otherCircle: string;
  let flaggedStudent: string;

  const get = async (accountId: string, path: string) =>
    request(t.app.getHttpServer())
      .get(`/api/v1${path}`)
      .set(bearer(await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(accountId)));

  async function seedMosque(managerAccountId: string) {
    const id = newId();
    await t.prisma.mosque.create({
      data: { id, name: 'Mosque', managerAccountId, createdAt: LONG_AGO },
    });
    return id;
  }

  async function seedCircle(
    mosqueId: string,
    name: string,
    options: { scheduleDays?: number[]; status?: 'ACTIVE' | 'ARCHIVED'; createdAt?: Date } = {},
  ) {
    const id = newId();
    await t.prisma.circle.create({
      data: {
        id,
        mosqueId,
        name,
        teacherAccountId: teacher,
        scheduleDays: options.scheduleDays ?? [],
        status: options.status ?? 'ACTIVE',
        createdAt: options.createdAt ?? LONG_AGO,
      },
    });
    return id;
  }

  async function seedStudent(
    fullName: string,
    circleId: string,
    mosqueId: string,
    options: { startedAt?: Date; status?: 'ACTIVE' | 'INACTIVE' } = {},
  ) {
    const id = newId();
    const active = (options.status ?? 'ACTIVE') === 'ACTIVE';
    await t.prisma.student.create({
      data: {
        id,
        fullName,
        status: options.status ?? 'ACTIVE',
        currentCircleId: active ? circleId : null,
        currentMosqueId: mosqueId,
        createdAt: LONG_AGO,
      },
    });
    await t.prisma.enrollment.create({
      data: {
        id: newId(),
        studentId: id,
        circleId,
        mosqueId,
        startedAt: options.startedAt ?? LONG_AGO,
        endedAt: active ? null : LONG_AGO,
      },
    });
    return id;
  }

  async function seedSession(circleId: string, mosqueId: string, date: string) {
    const id = newId();
    await t.prisma.session.create({
      data: {
        id,
        circleId,
        mosqueId,
        date,
        kind: 'SCHEDULED',
        openedBy: teacher,
        openedAt: new Date(`${date}T06:00:00Z`),
      },
    });
    return id;
  }

  async function seedAttendance(
    sessionId: string,
    studentId: string,
    mosqueId: string,
    status: AttendanceStatus,
  ) {
    await t.prisma.attendanceRecord.create({
      data: {
        id: newId(),
        sessionId,
        studentId,
        mosqueId,
        status,
        recordedBy: teacher,
        recordedAt: NOW,
        updatedAt: NOW,
        arrivedAt: NOW,
      },
    });
  }

  async function seedRecitation(
    studentId: string,
    circleId: string,
    mosqueId: string,
    recordedAt: string,
    range: AyahRange,
    grade: Grade = 'GOOD',
  ) {
    await t.prisma.recitation.create({
      data: {
        id: newId(),
        idempotencyKey: newId(),
        submissionHash: 'seeded',
        studentId,
        circleId,
        mosqueId,
        recordedBy: teacher,
        recordedAt: new Date(recordedAt),
        updatedAt: new Date(recordedAt),
        fromSurah: range.from.surah,
        fromAyah: range.from.ayah,
        toSurah: range.to.surah,
        toAyah: range.to.ayah,
        fromGlobal: mushaf.globalIndex(range.from),
        toGlobal: mushaf.globalIndex(range.to),
        grade,
      },
    });
  }

  beforeAll(async () => {
    t = await createTestApp({ overrides: [{ provide: CLOCK, useValue: new FixedClock(NOW) }] });
    manager = (await seedAccount(t, '+963944930001')).accountId;
    otherManager = (await seedAccount(t, '+963944930002')).accountId;
    teacher = (await seedAccount(t, '+963944930003', { fullName: 'بلال حداد' })).accountId;
    mosque = await seedMosque(manager);
    otherMosque = await seedMosque(otherManager);
    // Meets on Thursdays (4); yesterday 2026-11-19 was one, with no session.
    circle = await seedCircle(mosque, 'حلقة أ', { scheduleDays: [4] });
    await seedCircle(mosque, 'حلقة مؤرشفة', { scheduleDays: [4], status: 'ARCHIVED' });
    otherCircle = await seedCircle(otherMosque, 'حلقة ب', { scheduleDays: [4] });

    flaggedStudent = await seedStudent('أحمد', circle, mosque);
    const newcomer = await seedStudent('بلال', circle, mosque, {
      startedAt: new Date('2026-11-15T08:00:00Z'),
    });
    await seedStudent('تامر', circle, mosque, { status: 'INACTIVE' });

    for (const date of ['2026-11-02', '2026-11-03', '2026-11-04']) {
      const session = await seedSession(circle, mosque, date);
      await seedAttendance(session, flaggedStudent, mosque, 'ABSENT');
    }
    const [s1, s2, s3] = await Promise.all(
      ['2026-11-09', '2026-11-10', '2026-11-11'].map((date) => seedSession(circle, mosque, date)),
    );
    await seedAttendance(s1 ?? '', newcomer, mosque, 'PRESENT');
    await seedAttendance(s2 ?? '', newcomer, mosque, 'LATE');
    await seedAttendance(s3 ?? '', newcomer, mosque, 'EXCUSED');
    const october = await seedSession(circle, mosque, '2026-10-31');
    await seedAttendance(october, newcomer, mosque, 'ABSENT');

    // 2026-10-31T22:30Z is 2026-11-01 01:30 in Damascus: November.
    await seedRecitation(flaggedStudent, circle, mosque, '2026-10-31T22:30:00Z', NABA);
    await seedRecitation(flaggedStudent, circle, mosque, '2026-11-05T08:00:00Z', FATIHA);
    await seedRecitation(newcomer, circle, mosque, '2026-11-18T08:00:00Z', NABA, 'REPEAT');
    // Made in another mosque: neither counted nor refreshing the last recitation.
    await seedRecitation(flaggedStudent, otherCircle, otherMosque, '2026-11-19T08:00:00Z', NABA);
  }, 120_000);

  afterAll(async () => {
    await t?.close();
  });

  describe('GET /mosques/:id/overview', () => {
    it('month boundary uses Damascus time: recitation at 2026-10-31T22:30Z counts for November', async () => {
      const r = expectStatus(await get(manager, `/mosques/${mosque}/overview?month=2026-11`), 200);
      expect(r.body).toEqual({
        month: '2026-11',
        circles: [
          {
            circleId: circle,
            name: 'حلقة أ',
            teacherName: 'بلال حداد',
            teacherPhone: '+963944930003',
            studentCount: 2,
            attendanceRate: 2 / 6, // PRESENT + LATE of 3 ABSENT, PRESENT, LATE, EXCUSED
            pagesRecited: mushaf.pagesOf(NABA).length + mushaf.pagesOf(FATIHA).length,
          },
        ],
      });
      const october = expectStatus(
        await get(manager, `/mosques/${mosque}/overview?month=2026-10`),
        200,
      );
      expect(october.body.circles[0]).toMatchObject({ pagesRecited: 0, attendanceRate: 0 });
    });

    it('defaults to the current Damascus month', async () => {
      const r = expectStatus(await get(manager, `/mosques/${mosque}/overview`), 200);
      expect(r.body.month).toBe('2026-11');
    });

    it('attendanceRate is null when there are no records', async () => {
      const r = expectStatus(await get(manager, `/mosques/${mosque}/overview?month=2026-09`), 200);
      expect(r.body.circles[0]).toMatchObject({ attendanceRate: null, pagesRecited: 0 });
    });

    it('rejects a malformed month with 400', async () => {
      const r = expectStatus(await get(manager, `/mosques/${mosque}/overview?month=2026-13`), 400);
      expect(r.body.error.code).toBe('VALIDATION_FAILED');
    });

    it('is for the manager of the mosque only', async () => {
      expectStatus(await get(otherManager, `/mosques/${mosque}/overview`), 403);
      expectStatus(await get(teacher, `/mosques/${mosque}/overview`), 403);
      expectStatus(await get(manager, `/mosques/${UNKNOWN_ID}/overview`), 404);
      expectStatus(await get(manager, '/mosques/not-a-uuid/overview'), 400);
    });
  });

  describe('GET /mosques/:id/attention', () => {
    it('lists students without recitation, frequent absences, and missed sessions', async () => {
      const r = expectStatus(await get(manager, `/mosques/${mosque}/attention`), 200);
      expect(r.body).toEqual({
        studentsWithoutRecitation: [
          {
            studentId: flaggedStudent,
            name: 'أحمد',
            circleName: 'حلقة أ',
            lastRecitationAt: '2026-11-05T08:00:00.000Z',
          },
        ],
        frequentAbsences: [
          { studentId: flaggedStudent, name: 'أحمد', circleName: 'حلقة أ', absences: 3 },
        ],
        missedSessions: [{ circleId: circle, name: 'حلقة أ', date: '2026-11-19' }],
      });
    });

    it('is for the manager of the mosque only', async () => {
      expectStatus(await get(otherManager, `/mosques/${mosque}/attention`), 403);
      expectStatus(await get(manager, `/mosques/${UNKNOWN_ID}/attention`), 404);
    });

    it('counts the 14 days from the start of the stay in the mosque, not the current circle', async () => {
      const second = await seedCircle(mosque, 'حلقة ج');
      const enrolled = async (fullName: string, stays: [Date, Date | null, string][]) => {
        const id = newId();
        await t.prisma.student.create({
          data: {
            id,
            fullName,
            currentCircleId: second,
            currentMosqueId: mosque,
            createdAt: LONG_AGO,
          },
        });
        for (const [startedAt, endedAt, circleId] of stays) {
          await t.prisma.enrollment.create({
            data: { id: newId(), studentId: id, circleId, mosqueId: mosque, startedAt, endedAt },
          });
        }
        return id;
      };
      const movedAt = new Date('2026-11-15T08:00:00Z');
      // Moved between the mosque's circles 5 days ago: still in the mosque since long ago.
      const moved = await enrolled('سامر', [
        [LONG_AGO, movedAt, circle],
        [movedAt, null, second],
      ]);
      // Back after months away: the stay restarted 5 days ago.
      const returned = await enrolled('ناصر', [
        [LONG_AGO, new Date('2026-06-01T08:00:00Z'), circle],
        [movedAt, null, second],
      ]);

      const r = expectStatus(await get(manager, `/mosques/${mosque}/attention`), 200);
      const flagged = (r.body.studentsWithoutRecitation as { studentId: string }[]).map(
        (s) => s.studentId,
      );
      expect(flagged).toContain(moved);
      expect(flagged).not.toContain(returned);
    });

    it('reads a deactivated mosque', async () => {
      await t.prisma.mosque.update({
        where: { id: otherMosque },
        data: { status: 'DEACTIVATED', deactivatedAt: NOW },
      });
      const r = expectStatus(await get(otherManager, `/mosques/${otherMosque}/attention`), 200);
      expect(r.body.missedSessions).toEqual([
        { circleId: otherCircle, name: 'حلقة ب', date: '2026-11-19' },
      ]);
    });
  });
});
