import request from 'supertest';
import {
  ACCESS_TOKEN_SERVICE,
  type AccessTokenService,
} from '../../src/modules/identity/application/token.port';
import { memorizedWordCount } from '../../src/modules/progress/domain/progress-calculator';
import type { AyahRange } from '../../src/modules/quran';
import { newId } from '../../src/shared/domain/ids';
import { bearer, seedAccount } from '../support/auth-helpers';
import { sharedMushafIndex } from '../support/mushaf';
import { createTestApp, type TestApp } from '../support/test-app';

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';
const NABA: AyahRange = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
const FATIHA: AyahRange = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };

interface ProgressBody {
  memorizedWords: number;
  totalWords: number;
  percent: number;
  pages: ('FULL' | 'PARTIAL' | 'NONE')[];
  surahs: { surah: number; status: 'FULL' | 'PARTIAL' | 'NONE' }[];
  sources: { app: number; paper: number };
}

/** Fails with the response body, which says why, when the status is not the expected one. */
function expectStatus(r: request.Response, status: number): request.Response {
  if (r.status !== status) {
    throw new Error(`expected ${status}, got ${r.status}: ${JSON.stringify(r.body)}`);
  }
  return r;
}

describe('progress', () => {
  const mushaf = sharedMushafIndex();
  const words = (ranges: AyahRange[]) => memorizedWordCount(ranges, mushaf);
  let t: TestApp;
  let admin: string;
  let managerA: string;
  let managerB: string;
  let teacherA: string;
  let teacherB: string;
  let mosqueB: string;
  let circleA: string;
  let circleB: string;
  let phoneSeq = 0;

  const newPhone = () => `+96394492${String(++phoneSeq).padStart(4, '0')}`;
  const http = () => request(t.app.getHttpServer());
  /** Requests as the account, signing an access token directly. */
  const as = (accountId: string) => {
    const auth = async () =>
      bearer(await t.app.get<AccessTokenService>(ACCESS_TOKEN_SERVICE).sign(accountId));
    return {
      get: async (path: string) =>
        http()
          .get(`/api/v1${path}`)
          .set(await auth()),
      post: async (path: string, body: object = {}) =>
        http()
          .post(`/api/v1${path}`)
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

  async function addStudent() {
    const phone = newPhone();
    const r = expectStatus(
      await as(teacherA).post(`/circles/${circleA}/students`, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [{ phone, name: 'Guardian' }],
      }),
      201,
    );
    const guardian = await t.prisma.account.findUniqueOrThrow({ where: { phone } });
    return { id: (r.body as { student: { id: string } }).student.id, guardian: guardian.id };
  }

  async function recite(studentId: string, range: AyahRange, grade: string, by: string) {
    expectStatus(
      await as(by).post(`/students/${studentId}/recitations`, {
        idempotencyKey: newId(),
        ...range,
        grade,
        mistakes: [],
      }),
      201,
    );
  }

  async function progressOf(studentId: string, by: string): Promise<ProgressBody> {
    return expectStatus(await as(by).get(`/students/${studentId}/progress`), 200)
      .body as ProgressBody;
  }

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
    t = await createTestApp();
    admin = (await seedAccount(t, '+963944820000', { isPlatformAdmin: true })).accountId;
    managerA = (await seedAccount(t, '+963944820001')).accountId;
    managerB = (await seedAccount(t, '+963944820002')).accountId;
    teacherA = (await seedAccount(t, '+963944820003')).accountId;
    teacherB = (await seedAccount(t, '+963944820004')).accountId;
    const createMosque = async (name: string, managerPhone: string) => {
      const r = expectStatus(
        await as(admin).post('/admin/mosques', { name, managerPhone, managerName: 'Manager' }),
        201,
      );
      return (r.body as { mosque: { id: string } }).mosque.id;
    };
    const mosqueA = await createMosque('Mosque A', '+963944820001');
    mosqueB = await createMosque('Mosque B', '+963944820002');
    circleA = await createCircle(managerA, mosqueA, '+963944820003');
    circleB = await createCircle(managerB, mosqueB, '+963944820004');
  });
  afterAll(async () => {
    await t.close();
  });

  it('a new student: 0%, 604 pages and 114 surahs all NONE', async () => {
    const student = await addStudent();
    const progress = await progressOf(student.id, student.guardian);
    expect(progress).toMatchObject({
      memorizedWords: 0,
      totalWords: mushaf.totalWords,
      percent: 0,
      sources: { app: 0, paper: 0 },
    });
    expect(progress.pages).toHaveLength(604);
    expect(progress.pages.every((s) => s === 'NONE')).toBe(true);
    expect(progress.surahs).toHaveLength(114);
    expect(progress.surahs.every((s) => s.status === 'NONE')).toBe(true);
  });

  it('paper juz 30 + passing recitation, REPEAT ignored, overlaps counted once', async () => {
    const student = await addStudent();
    expectStatus(
      await as(teacherA).post(`/students/${student.id}/paper-history`, {
        entries: [{ kind: 'JUZ', number: 30 }],
      }),
      201,
    );
    await recite(student.id, NABA, 'VERY_GOOD', teacherA);
    await recite(student.id, FATIHA, 'REPEAT', teacherA);
    const juz30 = mushaf.juzRange(30);
    const progress = await progressOf(student.id, student.guardian);
    expect(progress.memorizedWords).toBe(words([juz30]));
    expect(progress.sources).toEqual({ app: words([NABA]), paper: words([juz30]) });
    expect(progress.percent).toBe(Math.round((words([juz30]) * 1000) / mushaf.totalWords) / 10);
    progress.pages.forEach((status, i) => {
      expect({ page: i + 1, status }).toEqual({
        page: i + 1,
        status: i + 1 >= 582 ? 'FULL' : 'NONE',
      });
    });
    expect(progress.surahs[77]).toEqual({ surah: 78, status: 'FULL' });
    expect(progress.surahs[0]).toEqual({ surah: 1, status: 'NONE' });
  });

  it("after a transfer the old mosque's manager sees progress from its own records only", async () => {
    const student = await addStudent();
    await recite(student.id, NABA, 'GOOD', teacherA);
    await transferToB(student);
    expectStatus(
      await as(teacherB).post(`/students/${student.id}/paper-history`, {
        entries: [{ kind: 'JUZ', number: 1 }],
      }),
      201,
    );
    await recite(student.id, FATIHA, 'EXCELLENT', teacherB);

    const former = await progressOf(student.id, managerA);
    expect(former.sources).toEqual({ app: words([NABA]), paper: 0 });
    expect(former.pages[0]).toBe('NONE');
    expect(former.surahs[77]).toEqual({ surah: 78, status: 'FULL' });

    const current = await progressOf(student.id, managerB);
    expect(current.sources).toEqual({
      app: words([NABA, FATIHA]),
      paper: words([mushaf.juzRange(1)]),
    });
    expect(current.pages[0]).toBe('FULL');
    expect(await progressOf(student.id, student.guardian)).toEqual(current);

    const formerTeacher = await as(teacherA).get(`/students/${student.id}/progress`);
    expect({ status: formerTeacher.status, code: formerTeacher.body.error?.code }).toEqual({
      status: 403,
      code: 'NOT_ALLOWED',
    });
  });

  it('403 for a stranger, 404 for an unknown student, 400 for a malformed id', async () => {
    const student = await addStudent();
    const stranger = await as(teacherB).get(`/students/${student.id}/progress`);
    expect({ status: stranger.status, code: stranger.body.error?.code }).toEqual({
      status: 403,
      code: 'NOT_ALLOWED',
    });
    const unknown = await as(managerA).get(`/students/${UNKNOWN_ID}/progress`);
    expect({ status: unknown.status, code: unknown.body.error?.code }).toEqual({
      status: 404,
      code: 'STUDENT_NOT_FOUND',
    });
    const malformed = await as(managerA).get('/students/not-a-uuid/progress');
    expect({ status: malformed.status, code: malformed.body.error?.code }).toEqual({
      status: 400,
      code: 'VALIDATION_FAILED',
    });
  });
});
