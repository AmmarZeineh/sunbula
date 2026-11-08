import request from 'supertest';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';
import { PaperHistoryReader } from '../../src/modules/paper-history';

interface EntryBody {
  id: string;
  studentId: string;
  mosqueId: string;
  kind: 'JUZ' | 'SURAH';
  number: number;
  status: 'ACTIVE' | 'REVOKED';
  enteredBy: string;
  enteredAt: string;
  revokedAt: string | null;
  revokedBy: string | null;
}

describe('paper history', () => {
  let t: TestApp;
  let admin: LoggedIn;
  let managerA: LoggedIn;
  let managerB: LoggedIn;
  let teacherA: LoggedIn;
  let teacherA2: LoggedIn;
  let teacherB: LoggedIn;
  let mosqueA: string;
  let mosqueB: string;
  let circleA: string;
  let circleB: string;
  let phoneSeq = 0;

  const http = () => request(t.app.getHttpServer());
  const as = (token: string) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(token)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(token)),
  });
  const newPhone = () => `+96394480${String(++phoneSeq).padStart(4, '0')}`;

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
    const created = r.body as {
      student: { id: string };
      invites: { invite?: { code: string } }[];
    };
    const redeemed = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone, code: created.invites[0]?.invite?.code, password: 'guardian-pass' })
      .expect(200);
    return {
      studentId: created.student.id,
      guardianToken: (redeemed.body as { accessToken: string }).accessToken,
    };
  }

  /** Mosque A's manager releases the student and mosque B's manager places them in circle B. */
  async function transferToB(studentId: string): Promise<void> {
    const code = await as(managerA.accessToken)
      .post(`/students/${studentId}/transfer-codes`)
      .expect(201);
    await as(managerB.accessToken)
      .post(`/mosques/${mosqueB}/transfers`, { code: code.body.code, circleId: circleB })
      .expect(201);
  }

  const record = (studentId: string, entries: object[], token = teacherA.accessToken) =>
    as(token).post(`/students/${studentId}/paper-history`, { entries });

  async function recorded(studentId: string, entries: object[]): Promise<EntryBody[]> {
    const r = await record(studentId, entries).expect(201);
    return (r.body as { entries: EntryBody[] }).entries;
  }

  async function expectError(pending: request.Test, status: number, code: string): Promise<void> {
    const r = await pending.expect(status);
    expect(r.body.error.code).toBe(code);
  }

  beforeAll(async () => {
    t = await createTestApp();
    admin = await seedLoggedIn(t, '+963944700000', { isPlatformAdmin: true });
    managerA = await seedLoggedIn(t, '+963944700001');
    managerB = await seedLoggedIn(t, '+963944700002');
    teacherA = await seedLoggedIn(t, '+963944700003');
    teacherA2 = await seedLoggedIn(t, '+963944700004');
    teacherB = await seedLoggedIn(t, '+963944700005');
    mosqueA = await createMosque('Mosque A', managerA.phone);
    mosqueB = await createMosque('Mosque B', managerB.phone);
    circleA = await createCircle(managerA, mosqueA, teacherA.phone);
    await createCircle(managerA, mosqueA, teacherA2.phone); // teacherA2 teaches another circle
    circleB = await createCircle(managerB, mosqueB, teacherB.phone);
  });
  afterAll(async () => {
    await t.close();
  });

  it('records juz and surah entries snapshotting the mosque; guardian reads them', async () => {
    const { studentId, guardianToken } = await studentWithGuardian();
    const entries = await recorded(studentId, [
      { kind: 'JUZ', number: 30 },
      { kind: 'SURAH', number: 2 },
    ]);
    expect(entries).toEqual([
      {
        id: expect.any(String),
        studentId,
        mosqueId: mosqueA,
        kind: 'JUZ',
        number: 30,
        status: 'ACTIVE',
        enteredBy: teacherA.accountId,
        enteredAt: expect.any(String),
        revokedAt: null,
        revokedBy: null,
      },
      expect.objectContaining({ kind: 'SURAH', number: 2, status: 'ACTIVE' }),
    ]);
    const listed = await as(guardianToken).get(`/students/${studentId}/paper-history`).expect(200);
    expect(listed.body).toEqual(entries);
    await as(managerA.accessToken).get(`/students/${studentId}/paper-history`).expect(200);
  });

  it('rejects JUZ 31 → 400 INVALID_JUZ and SURAH 115 → 400 INVALID_SURAH, storing nothing', async () => {
    const { studentId } = await studentWithGuardian();
    await expectError(
      record(studentId, [
        { kind: 'JUZ', number: 1 },
        { kind: 'JUZ', number: 31 },
      ]),
      400,
      'INVALID_JUZ',
    );
    await expectError(record(studentId, [{ kind: 'SURAH', number: 115 }]), 400, 'INVALID_SURAH');
    expect(await t.prisma.paperHistoryEntry.count({ where: { studentId } })).toBe(0);
  });

  it('rejects malformed bodies → 400 VALIDATION_FAILED', async () => {
    const { studentId } = await studentWithGuardian();
    const tooMany = Array.from({ length: 31 }, (_, i) => ({ kind: 'SURAH', number: i + 1 }));
    for (const entries of [
      [],
      tooMany,
      [{ kind: 'PAGE', number: 1 }],
      [{ kind: 'JUZ', number: 1.5 }],
    ]) {
      await expectError(record(studentId, entries), 400, 'VALIDATION_FAILED');
    }
    await expectError(
      as(teacherA.accessToken).post('/paper-history/not-a-uuid/revoke'),
      400,
      'VALIDATION_FAILED',
    );
  });

  it('ignores a duplicate active entry: a retry returns the same entries, one row each', async () => {
    const { studentId } = await studentWithGuardian();
    const body = [
      { kind: 'JUZ', number: 30 },
      { kind: 'JUZ', number: 30 },
    ];
    const first = await recorded(studentId, body);
    expect(first).toHaveLength(1);
    const [retryA, retryB] = await Promise.all([
      record(studentId, body).expect(201),
      record(studentId, body).expect(201),
    ]);
    expect(retryA.body.entries).toEqual(first);
    expect(retryB.body.entries).toEqual(first);
    expect(await t.prisma.paperHistoryEntry.count({ where: { studentId } })).toBe(1);
  });

  it('the partial unique index refuses a second active row for the same item', async () => {
    const { studentId } = await studentWithGuardian();
    const [entry] = await recorded(studentId, [{ kind: 'SURAH', number: 18 }]);
    const row = await t.prisma.paperHistoryEntry.findUniqueOrThrow({ where: { id: entry?.id } });
    await expect(
      t.prisma.paperHistoryEntry.create({
        data: { ...row, id: '019a4f00-0000-7000-8000-0000000000aa' },
      }),
    ).rejects.toMatchObject({ code: 'P2002' });
  });

  it('revokes idempotently; revoked entries stay listed, flagged, and leave activeRanges', async () => {
    const { studentId, guardianToken } = await studentWithGuardian();
    const [juz, surah] = await recorded(studentId, [
      { kind: 'JUZ', number: 30 },
      { kind: 'SURAH', number: 2 },
    ]);
    const revoked = await as(teacherA.accessToken)
      .post(`/paper-history/${surah?.id}/revoke`)
      .expect(200);
    expect(revoked.body).toEqual({
      ...surah,
      status: 'REVOKED',
      revokedAt: expect.any(String),
      revokedBy: teacherA.accountId,
    });
    const again = await as(managerA.accessToken)
      .post(`/paper-history/${surah?.id}/revoke`)
      .expect(200);
    expect(again.body).toEqual(revoked.body);

    const listed = await as(guardianToken).get(`/students/${studentId}/paper-history`).expect(200);
    expect(listed.body).toEqual([juz, revoked.body]);
    const ranges = await t.app.get(PaperHistoryReader).activeRanges(studentId);
    expect(ranges).toEqual([{ from: { surah: 78, ayah: 1 }, to: { surah: 114, ayah: 6 } }]);

    // Recording a revoked item again makes a new active entry.
    const [renewed] = await recorded(studentId, [{ kind: 'SURAH', number: 2 }]);
    expect(renewed?.id).not.toBe(surah?.id);
  });

  it('forbids the teacher of another circle, other mosques and guardians from writing', async () => {
    const { studentId, guardianToken } = await studentWithGuardian();
    const [entry] = await recorded(studentId, [{ kind: 'JUZ', number: 1 }]);
    for (const token of [
      teacherA2.accessToken,
      teacherB.accessToken,
      managerB.accessToken,
      guardianToken,
    ]) {
      await expectError(record(studentId, [{ kind: 'JUZ', number: 2 }], token), 403, 'NOT_ALLOWED');
      await expectError(as(token).post(`/paper-history/${entry?.id}/revoke`), 403, 'NOT_ALLOWED');
    }
    for (const token of [teacherA2.accessToken, teacherB.accessToken]) {
      await expectError(as(token).get(`/students/${studentId}/paper-history`), 403, 'NOT_ALLOWED');
    }
    await expectError(
      as(teacherA.accessToken).post('/paper-history/019a4f00-0000-7000-8000-000000000000/revoke'),
      404,
      'PAPER_HISTORY_ENTRY_NOT_FOUND',
    );
  });

  it('refuses writes for an inactive student → 409 STUDENT_INACTIVE', async () => {
    const { studentId } = await studentWithGuardian();
    const [entry] = await recorded(studentId, [{ kind: 'JUZ', number: 1 }]);
    await as(managerA.accessToken).post(`/students/${studentId}/deactivate`).expect(200);
    await expectError(
      record(studentId, [{ kind: 'JUZ', number: 2 }], managerA.accessToken),
      409,
      'STUDENT_INACTIVE',
    );
    await expectError(
      as(managerA.accessToken).post(`/paper-history/${entry?.id}/revoke`),
      409,
      'STUDENT_INACTIVE',
    );
  });

  it('after a transfer: old manager sees only old entries; new mosque cannot revoke them', async () => {
    const { studentId } = await studentWithGuardian();
    const [oldEntry] = await recorded(studentId, [{ kind: 'JUZ', number: 30 }]);
    await transferToB(studentId);
    // Teacher A no longer teaches the student.
    await expectError(record(studentId, [{ kind: 'JUZ', number: 29 }]), 403, 'NOT_ALLOWED');
    const created = await record(
      studentId,
      [{ kind: 'JUZ', number: 29 }],
      teacherB.accessToken,
    ).expect(201);
    const newEntry = (created.body as { entries: EntryBody[] }).entries[0];
    expect(newEntry?.mosqueId).toBe(mosqueB);

    const oldView = await as(managerA.accessToken)
      .get(`/students/${studentId}/paper-history`)
      .expect(200);
    expect(oldView.body.map((e: EntryBody) => e.id)).toEqual([oldEntry?.id]);
    const newView = await as(managerB.accessToken)
      .get(`/students/${studentId}/paper-history`)
      .expect(200);
    expect(newView.body.map((e: EntryBody) => e.id)).toEqual([oldEntry?.id, newEntry?.id]);

    await expectError(
      as(managerB.accessToken).post(`/paper-history/${oldEntry?.id}/revoke`),
      403,
      'NOT_ALLOWED',
    );
    await expectError(
      as(managerA.accessToken).post(`/paper-history/${oldEntry?.id}/revoke`),
      403,
      'NOT_ALLOWED',
    );
    await as(teacherB.accessToken).post(`/paper-history/${newEntry?.id}/revoke`).expect(200);
  });
});
