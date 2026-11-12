import request from 'supertest';
import { bearer, login, seedLoggedIn, type LoggedIn } from '../support/auth-helpers';
import { createTestApp, type TestApp } from '../support/test-app';

interface AdminBody {
  accountId: string;
  phone: string;
  fullName: string | null;
  hasPassword: boolean;
  isOwner: boolean;
}

interface InviteBody {
  code: string;
  message: string;
  whatsappUrl: string;
  expiresAt: string;
}

describe('admin admins', () => {
  let t: TestApp;
  let owner: LoggedIn;
  let admin: LoggedIn;
  let teacher: LoggedIn;

  const http = () => request(t.app.getHttpServer());
  const as = (token: string) => ({
    post: (path: string, body: object = {}) =>
      http().post(`/api/v1${path}`).set(bearer(token)).send(body),
    get: (path: string) => http().get(`/api/v1${path}`).set(bearer(token)),
  });

  beforeAll(async () => {
    t = await createTestApp();
    owner = await seedLoggedIn(t, '+963944670000', { isPlatformAdmin: true, fullName: 'Owner' });
    await t.prisma.account.update({
      where: { id: owner.accountId },
      data: { isOwnerAdmin: true },
    });
    admin = await seedLoggedIn(t, '+963944670001', { isPlatformAdmin: true, fullName: 'Zaid' });
    teacher = await seedLoggedIn(t, '+963944670002', { fullName: 'Bilal' });
  });
  afterAll(async () => {
    await t.close();
  });

  it('non-admin gets 403 on every admins route', async () => {
    const routes = [
      as(teacher.accessToken).get('/admin/admins'),
      as(teacher.accessToken).post('/admin/admins', { phone: '+963944670009', fullName: 'X' }),
      as(teacher.accessToken).post(`/admin/admins/${admin.accountId}/invite`),
      as(teacher.accessToken).post(`/admin/admins/${admin.accountId}/revoke`),
    ];
    for (const r of await Promise.all(routes)) {
      expect(r.status).toBe(403);
      expect(r.body.error.code).toBe('NOT_ALLOWED');
    }
    expect(await t.prisma.account.count({ where: { phone: '+963944670009' } })).toBe(0);
  });

  it('the list puts the owner first', async () => {
    const r = await as(admin.accessToken).get('/admin/admins').expect(200);
    const list = r.body as AdminBody[];
    expect(list[0]).toEqual({
      accountId: owner.accountId,
      phone: '+963944670000',
      fullName: 'Owner',
      hasPassword: true,
      isOwner: true,
    });
    expect(list.map((a) => a.fullName)).toEqual(['Owner', 'Zaid']);
  });

  it('an added admin redeems the code and can list mosques', async () => {
    const r = await as(admin.accessToken)
      .post('/admin/admins', { phone: '0944 670 003', fullName: 'Ahmad' })
      .expect(201);
    const { admin: added, invite } = r.body as { admin: AdminBody; invite: InviteBody };
    expect(added).toMatchObject({ phone: '+963944670003', hasPassword: false, isOwner: false });
    expect(invite.message).toBe(
      'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\n' +
        `رمز الدعوة: ${invite.code}\n` +
        'افتح لوحة إدارة سنبلة وأدخل رقم هاتفك ورمز الدعوة.',
    );
    const redeemed = await http()
      .post('/api/v1/auth/redeem')
      .send({ phone: '+963944670003', code: invite.code, password: 'new-admin-pass' })
      .expect(200);
    await as((redeemed.body as { accessToken: string }).accessToken)
      .get('/admin/mosques')
      .expect(200);
  });

  it('an existing teacher becomes an admin without a code and keeps signing in', async () => {
    const r = await as(owner.accessToken)
      .post('/admin/admins', { phone: teacher.phone, fullName: 'Ignored' })
      .expect(201);
    expect(r.body).not.toHaveProperty('invite');
    expect((r.body as { admin: AdminBody }).admin.fullName).toBe('Bilal');
    await as(teacher.accessToken).get('/admin/admins').expect(200);
    await as(owner.accessToken).post(`/admin/admins/${teacher.accountId}/revoke`).expect(204);
  });

  it('adding an admin twice is 409 ALREADY_ADMIN', async () => {
    const r = await as(owner.accessToken)
      .post('/admin/admins', { phone: admin.phone, fullName: 'Zaid' })
      .expect(409);
    expect(r.body.error.code).toBe('ALREADY_ADMIN');
  });

  it('a new code for an admin; never for the owner admin', async () => {
    await as(owner.accessToken).post(`/admin/admins/${admin.accountId}/invite`).expect(201);
    const r = await as(admin.accessToken)
      .post(`/admin/admins/${owner.accountId}/invite`)
      .expect(403);
    expect(r.body.error.code).toBe('OWNER_ADMIN');
    const notAdmin = await as(admin.accessToken)
      .post(`/admin/admins/${teacher.accountId}/invite`)
      .expect(404);
    expect(notAdmin.body.error.code).toBe('ACCOUNT_NOT_FOUND');
  });

  it('nobody removes themselves or the owner admin', async () => {
    const self = await as(admin.accessToken)
      .post(`/admin/admins/${admin.accountId}/revoke`)
      .expect(409);
    expect(self.body.error.code).toBe('CANNOT_REVOKE_SELF');
    const ownerR = await as(admin.accessToken)
      .post(`/admin/admins/${owner.accountId}/revoke`)
      .expect(403);
    expect(ownerR.body.error.code).toBe('OWNER_ADMIN');
  });

  it("a revoked admin's next request is 403 and its refresh token is dead", async () => {
    const victim = await seedLoggedIn(t, '+963944670004', { isPlatformAdmin: true });
    await as(victim.accessToken).get('/admin/admins').expect(200);
    await as(owner.accessToken).post(`/admin/admins/${victim.accountId}/revoke`).expect(204);
    await as(victim.accessToken).get('/admin/admins').expect(403);
    await http()
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: victim.refreshToken })
      .expect(401);
    // The account itself stays: it signs in again, just not as an admin.
    const tokens = await login(t, victim.phone);
    await as(tokens.accessToken).get('/admin/admins').expect(403);
  });
});
