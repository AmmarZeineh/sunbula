import request from 'supertest';
import { createAdmin } from '../../src/cli/create-admin';
import { CLOCK } from '../../src/shared/domain/clock';
import { newId } from '../../src/shared/domain/ids';
import { LocalDate } from '../../src/shared/domain/local-date';
import { bearer, login } from '../support/auth-helpers';
import { FixedClock } from '../support/fixed-clock';
import { createTestApp, type TestApp } from '../support/test-app';

/**
 * 2026-11-20 21:30 UTC is 00:30 on Saturday 2026-11-21 in Damascus: "today" must already be the
 * local date, not the UTC one.
 */
const NOW = new Date('2026-11-20T21:30:00Z');
const SATURDAY = 6;

interface InviteBody {
  code: string;
}

/** Fails with the response body, which says why, when the status is not the expected one. */
function expectStatus(r: request.Response, status: number): request.Response {
  if (r.status !== status) {
    throw new Error(`expected ${status}, got ${r.status}: ${JSON.stringify(r.body)}`);
  }
  return r;
}

/**
 * The whole first week of a mosque, over real HTTP only: every actor gets in through the invite
 * the previous one sent. The database is read only to check the notification outbox.
 */
describe('end-to-end journey', () => {
  const clock = new FixedClock(NOW);
  let t: TestApp;

  const http = () => request(t.app.getHttpServer());

  async function redeem(phone: string, invite: InviteBody | undefined, password: string) {
    const r = expectStatus(
      await http()
        .post('/api/v1/auth/redeem')
        .send({ phone, code: invite?.code ?? '', password }),
      200,
    );
    return (r.body as { accessToken: string }).accessToken;
  }

  beforeAll(async () => {
    t = await createTestApp({ overrides: [{ provide: CLOCK, useValue: clock }] });
  });

  afterAll(async () => {
    await t.close();
  });

  it('runs from a new mosque to the manager overview', async () => {
    // The platform admin is created with the CLI, then logs in.
    await createAdmin(t.app, [
      '--phone',
      '+963944100001',
      '--password',
      'admin-password',
      '--name',
      'مدير المنصة',
    ]);
    const admin = (await login(t, '0944 100 001', 'admin-password')).accessToken;

    // Admin creates the mosque; the manager redeems the invite (number typed differently).
    const mosque = expectStatus(
      await http()
        .post('/api/v1/admin/mosques')
        .set(bearer(admin))
        .send({ name: 'جامع النور', managerPhone: '0944 100 002', managerName: 'خالد العلي' }),
      201,
    ).body as { mosque: { id: string; managerName: string | null }; invite?: InviteBody };
    expect(mosque.mosque.managerName).toBe('خالد العلي');
    const manager = await redeem('+963944100002', mosque.invite, 'manager-password');
    const mosqueId = mosque.mosque.id;

    // Manager creates a circle meeting today (Saturday in Damascus); the teacher redeems.
    const circle = expectStatus(
      await http()
        .post(`/api/v1/mosques/${mosqueId}/circles`)
        .set(bearer(manager))
        .send({
          name: 'حلقة الفجر',
          teacherPhone: '00963944100003',
          teacherName: 'بلال حداد',
          scheduleDays: [SATURDAY],
        }),
      201,
    ).body as { circle: { id: string; teacherName: string | null }; invite?: InviteBody };
    expect(circle.circle.teacherName).toBe('بلال حداد');
    const teacher = await redeem('944100003', circle.invite, 'teacher-password');
    const circleId = circle.circle.id;

    // Teacher adds a student with two guardians; the first guardian redeems.
    const created = expectStatus(
      await http()
        .post(`/api/v1/circles/${circleId}/students`)
        .set(bearer(teacher))
        .send({
          fullName: 'أحمد خالد',
          gender: 'MALE',
          guardians: [
            { phone: '0944100004', name: 'خالد أحمد' },
            { phone: '0944100005', name: 'مريم سعيد' },
          ],
        }),
      201,
    ).body as {
      student: { id: string };
      invites: { phone: string; invite?: InviteBody }[];
    };
    expect(created.invites.map((i) => i.phone)).toEqual(['+963944100004', '+963944100005']);
    expect(created.invites.every((i) => i.invite !== undefined)).toBe(true);
    const guardian = await redeem('+963 944 100 004', created.invites[0]?.invite, 'guardian-pw');
    const studentId = created.student.id;

    const me = expectStatus(await http().get('/api/v1/me').set(bearer(guardian)), 200).body as {
      fullName: string | null;
      roles: { role: string; studentId?: string }[];
    };
    expect(me.fullName).toBe('خالد أحمد');
    expect(me.roles).toEqual([expect.objectContaining({ role: 'GUARDIAN', studentId })]);

    // Teacher records what the student memorized on paper before the app: juz 30.
    expectStatus(
      await http()
        .post(`/api/v1/students/${studentId}/paper-history`)
        .set(bearer(teacher))
        .send({ entries: [{ kind: 'JUZ', number: 30 }] }),
      201,
    );

    // Teacher opens today's session and marks the student present.
    const session = expectStatus(
      await http().post(`/api/v1/circles/${circleId}/sessions`).set(bearer(teacher)).send({}),
      201,
    ).body as { id: string; date: string; kind: string };
    expect(session.date).toBe(LocalDate.today(clock).iso);
    expect(session.date).toBe('2026-11-21');
    expect(session.kind).toBe('SCHEDULED');
    const today = expectStatus(
      await http().get(`/api/v1/circles/${circleId}/sessions/today`).set(bearer(teacher)),
      200,
    ).body as { session: { id: string } | null };
    expect(today.session?.id).toBe(session.id);
    expectStatus(
      await http()
        .put(`/api/v1/sessions/${session.id}/attendance`)
        .set(bearer(teacher))
        .send({ records: [{ studentId, status: 'PRESENT' }] }),
      200,
    );

    // Teacher records the recitation of An-Naba with one forgotten word.
    const recitation = expectStatus(
      await http()
        .post(`/api/v1/students/${studentId}/recitations`)
        .set(bearer(teacher))
        .send({
          idempotencyKey: newId(),
          sessionId: session.id,
          from: { surah: 78, ayah: 1 },
          to: { surah: 78, ayah: 40 },
          grade: 'VERY_GOOD',
          mistakes: [{ surah: 78, ayah: 2, word: 1, type: 'FORGOT' }],
        }),
      201,
    ).body as { id: string };

    // The guardian sees the recitation, its mistake, and the progress.
    const page = expectStatus(
      await http().get(`/api/v1/students/${studentId}/recitations`).set(bearer(guardian)),
      200,
    ).body as { items: { id: string; mistakes: { type: string }[] }[] };
    expect(page.items.map((r) => r.id)).toEqual([recitation.id]);
    expect(page.items[0]?.mistakes).toEqual([{ surah: 78, ayah: 2, word: 1, type: 'FORGOT' }]);
    const progress = expectStatus(
      await http().get(`/api/v1/students/${studentId}/progress`).set(bearer(guardian)),
      200,
    ).body as { memorizedWords: number; percent: number };
    expect(progress.memorizedWords).toBeGreaterThan(0);
    expect(progress.percent).toBeGreaterThan(0);

    // The recitation, and only it, queued one notification.
    const events = await t.prisma.outboxEvent.findMany();
    expect(events.map((e) => e.type)).toEqual(['RECITATION_RECORDED']);

    // The manager's overview shows the circle, its teacher, and the recited pages.
    const overview = expectStatus(
      await http().get(`/api/v1/mosques/${mosqueId}/overview`).set(bearer(manager)),
      200,
    ).body as {
      month: string;
      circles: {
        circleId: string;
        teacherName: string | null;
        studentCount: number;
        attendanceRate: number | null;
        pagesRecited: number;
      }[];
    };
    expect(overview.month).toBe('2026-11');
    expect(overview.circles).toEqual([
      expect.objectContaining({
        circleId,
        teacherName: 'بلال حداد',
        studentCount: 1,
        attendanceRate: 1,
      }),
    ]);
    expect(overview.circles[0]?.pagesRecited).toBeGreaterThanOrEqual(1);
  });
});
