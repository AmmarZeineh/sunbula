import request from 'supertest';
import { bearer, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

interface InviteBody {
  code: string;
  expiresAt: string;
  whatsappUrl: string;
  message: string;
}

const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

describe('admin accounts', () => {
  let t: TestApp;
  let admin: LoggedIn;
  let managerA: LoggedIn;
  let managerB: LoggedIn;
  let mosqueA: string;
  let mosqueB: string;

  const http = () => request(t.app.getHttpServer());
  const as = (token: string) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(token)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(token)),
  });

  async function createMosque(name: string, managerPhone: string): Promise<string> {
    const r = await as(admin.accessToken)
      .post('/admin/mosques', { name, managerPhone, managerName: 'Manager' })
      .expect(201);
    return (r.body as { mosque: { id: string } }).mosque.id;
  }

  function redeem(phone: string, code: string, password = 'teacher-pass') {
    return http().post('/api/v1/auth/redeem').send({ phone, code, password });
  }

  beforeAll(async () => {
    t = await createTestApp();
    admin = await seedLoggedIn(t, '+963944800000', { isPlatformAdmin: true });
    managerA = await seedLoggedIn(t, '+963944800001');
    managerB = await seedLoggedIn(t, '+963944800002');
    mosqueA = await createMosque('Mosque A', managerA.phone);
    mosqueB = await createMosque('Mosque B', managerB.phone);
  });
  afterAll(async () => {
    await t.close();
  });

  it('unblocks a teacher in one mosque who is a guardian in another, whose invite every mosque withholds', async () => {
    const teacherPhone = '+963944810001';
    const created = await as(managerA.accessToken)
      .post(`/mosques/${mosqueA}/circles`, {
        name: 'Circle A',
        teacherPhone,
        teacherName: 'Teacher T',
        scheduleDays: [0],
      })
      .expect(201);
    const circleA = (created.body as { circle: { id: string } }).circle.id;
    const firstInvite = (created.body as { invite: InviteBody }).invite;

    const circleB = await as(managerB.accessToken)
      .post(`/mosques/${mosqueB}/circles`, {
        name: 'Circle B',
        teacherPhone: managerB.phone,
        teacherName: 'Manager',
        scheduleDays: [0],
      })
      .expect(201);
    const child = await as(managerB.accessToken)
      .post(`/circles/${(circleB.body as { circle: { id: string } }).circle.id}/students`, {
        fullName: 'Child',
        gender: 'MALE',
        guardians: [{ phone: '0944 810 001', name: 'Father' }],
      })
      .expect(201);
    expect(child.body.invites).toEqual([{ phone: teacherPhone, inviteWithheld: true }]);
    const studentId = (child.body as { student: { id: string } }).student.id;
    const account = await t.prisma.account.findUniqueOrThrow({ where: { phone: teacherPhone } });

    // Both mosques' own reissue routes withhold the code: neither is the account's only mosque.
    const teacherReissue = await as(managerA.accessToken)
      .post(`/circles/${circleA}/teacher/invite`)
      .expect(201);
    expect(teacherReissue.body).toEqual({ inviteWithheld: true });
    const guardianReissue = await as(managerB.accessToken)
      .post(`/students/${studentId}/guardians/${account.id}/invite`)
      .expect(201);
    expect(guardianReissue.body).toEqual({ inviteWithheld: true });

    const found = await as(admin.accessToken).get('/admin/accounts?phone=0944%20810%20001');
    expect(found.status).toBe(200);
    expect(found.body).toEqual({
      accountId: account.id,
      phone: teacherPhone,
      fullName: 'Teacher T',
      hasPassword: false,
      roles: expect.arrayContaining([
        expect.objectContaining({ role: 'TEACHER', circleId: circleA, mosqueId: mosqueA }),
        expect.objectContaining({ role: 'GUARDIAN', studentId, mosqueName: 'Mosque B' }),
      ]),
    });
    expect(found.body.roles).toHaveLength(2);

    const issued = await as(admin.accessToken)
      .post(`/admin/accounts/${account.id}/invite`)
      .expect(201);
    const invite = issued.body as InviteBody;
    expect(invite).toEqual({
      code: expect.any(String),
      expiresAt: expect.any(String),
      whatsappUrl: expect.stringContaining('https://wa.me/963944810001?'),
      message: expect.stringContaining(invite.code),
    });
    const stored = await t.prisma.invite.findFirstOrThrow({
      where: { accountId: account.id, revokedAt: null, usedAt: null },
    });
    expect(stored.issuedBy).toBe(admin.accountId);

    // The admin's code replaces the old one, and the teacher gets in with it.
    const stale = await redeem(teacherPhone, firstInvite.code).expect(409);
    expect(stale.body.error.code).toBe('INVITE_REVOKED');
    const tokens = await redeem(teacherPhone, invite.code).expect(200);
    const me = await as((tokens.body as { accessToken: string }).accessToken)
      .get('/me')
      .expect(200);
    expect(me.body.accountId).toBe(account.id);
  });

  it('resets an account that has a password (lost access): the old password stops working', async () => {
    const owner = await seedLoggedIn(t, '+963944810002', { password: 'old-password' });
    const found = await as(admin.accessToken).get(`/admin/accounts?phone=${owner.phone}`);
    expect(found.body).toMatchObject({ accountId: owner.accountId, hasPassword: true, roles: [] });

    const issued = await as(admin.accessToken)
      .post(`/admin/accounts/${owner.accountId}/invite`)
      .expect(201);
    await redeem(owner.phone, (issued.body as InviteBody).code, 'new-password').expect(200);

    await http()
      .post('/api/v1/auth/login')
      .send({ phone: owner.phone, password: 'old-password' })
      .expect(401);
    await http()
      .post('/api/v1/auth/login')
      .send({ phone: owner.phone, password: 'new-password' })
      .expect(200);
  });

  it('refuses a platform admin target with 403 NOT_ALLOWED, the caller itself included', async () => {
    const otherAdmin = await seedLoggedIn(t, '+963944810003', { isPlatformAdmin: true });
    for (const target of [otherAdmin.accountId, admin.accountId]) {
      const r = await as(admin.accessToken).post(`/admin/accounts/${target}/invite`).expect(403);
      expect(r.body.error.code).toBe('NOT_ALLOWED');
    }
    expect(await t.prisma.invite.count({ where: { accountId: otherAdmin.accountId } })).toBe(0);
    const found = await as(admin.accessToken)
      .get(`/admin/accounts?phone=${otherAdmin.phone}`)
      .expect(200);
    expect(found.body.roles).toEqual([{ role: 'ADMIN' }]);
  });

  it('answers 404 ACCOUNT_NOT_FOUND for an unknown account id or phone', async () => {
    const invite = await as(admin.accessToken)
      .post(`/admin/accounts/${UNKNOWN_ID}/invite`)
      .expect(404);
    expect(invite.body.error.code).toBe('ACCOUNT_NOT_FOUND');
    const lookup = await as(admin.accessToken).get('/admin/accounts?phone=0944819999').expect(404);
    expect(lookup.body.error.code).toBe('ACCOUNT_NOT_FOUND');
  });

  it('validates the path and the phone', async () => {
    const malformed = await as(admin.accessToken)
      .post('/admin/accounts/not-a-uuid/invite')
      .expect(400);
    expect(malformed.body.error.code).toBe('VALIDATION_FAILED');
    const missing = await as(admin.accessToken).get('/admin/accounts').expect(400);
    expect(missing.body.error.code).toBe('VALIDATION_FAILED');
    const invalid = await as(admin.accessToken).get('/admin/accounts?phone=12').expect(400);
    expect(invalid.body.error.code).toBe('INVALID_PHONE');
  });

  it('refuses anyone but a platform admin with 403 NOT_ALLOWED, a mosque manager included', async () => {
    const target = await seedLoggedIn(t, '+963944810004');
    const invite = await as(managerA.accessToken)
      .post(`/admin/accounts/${target.accountId}/invite`)
      .expect(403);
    expect(invite.body.error.code).toBe('NOT_ALLOWED');
    const lookup = await as(managerA.accessToken)
      .get(`/admin/accounts?phone=${target.phone}`)
      .expect(403);
    expect(lookup.body.error.code).toBe('NOT_ALLOWED');
    await http().get(`/api/v1/admin/accounts?phone=${target.phone}`).expect(401);
  });
});
