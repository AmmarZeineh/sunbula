import request from 'supertest';
import { IssueInviteService } from '../../src/modules/identity';
import { newId } from '../../src/shared/domain/ids';
import { createTestApp, type TestApp } from '../support/test-app';

const MESSAGE_TEMPLATE =
  'السلام عليكم، تمت دعوتك إلى تطبيق سنبلة لمتابعة حلقات تحفيظ القرآن الكريم.\nرمز الدعوة: {code}\nحمّل التطبيق من: {APP_DOWNLOAD_URL}\nثم افتح التطبيق وأدخل رقم هاتفك ورمز الدعوة.';

function jwtSub(token: string): string {
  const payload = token.split('.')[1] ?? '';
  return (JSON.parse(Buffer.from(payload, 'base64url').toString('utf8')) as { sub: string }).sub;
}

describe('auth', () => {
  let t: TestApp;
  let issuer: IssueInviteService;

  beforeAll(async () => {
    t = await createTestApp();
    issuer = t.app.get(IssueInviteService);
  });
  afterAll(async () => {
    await t.close();
  });

  const post = (path: string, body: object) =>
    request(t.app.getHttpServer())
      .post(`/api/v1${path}`)
      .send(body as Record<string, unknown>);

  async function accountIdOf(phone: string): Promise<string> {
    const row = await t.prisma.account.findUniqueOrThrow({ where: { phone } });
    return row.id;
  }

  async function seedInvite(phone: string) {
    const account = await t.prisma.account.upsert({
      where: { phone },
      create: { id: newId(), phone },
      update: {},
    });
    return issuer.issue(account.id, account.id);
  }

  async function seedActiveAccount(phone: string, password = 'sunbula-pass') {
    const { code } = await seedInvite(phone);
    const r = await post('/auth/redeem', { phone, code, password }).expect(200);
    return r.body as { accessToken: string; refreshToken: string };
  }

  it('redeems with a differently formatted phone and logs into the same account', async () => {
    const { code } = await seedInvite('+963944123456');
    const r = await post('/auth/redeem', {
      phone: '0944 123 456',
      code,
      password: 'sunbula-pass',
    }).expect(200);
    const accountId = await accountIdOf('+963944123456');
    expect(jwtSub(r.body.accessToken)).toBe(accountId);
    expect(typeof r.body.refreshToken).toBe('string');

    const login = await post('/auth/login', {
      phone: '+963 944 123 456',
      password: 'sunbula-pass',
    }).expect(200);
    expect(jwtSub(login.body.accessToken)).toBe(accountId);
    expect(await t.prisma.account.count()).toBeGreaterThanOrEqual(1);
    expect(await t.prisma.account.count({ where: { phone: '+963944123456' } })).toBe(1);
  });

  it('second redeem of same code → 409 INVITE_USED', async () => {
    const phone = '+963944100002';
    const { code } = await seedInvite(phone);
    await post('/auth/redeem', { phone, code, password: 'sunbula-pass' }).expect(200);
    const r = await post('/auth/redeem', { phone, code, password: 'other-pass' }).expect(409);
    expect(r.body.error.code).toBe('INVITE_USED');
  });

  it('5 wrong codes then right code → 409 INVITE_LOCKED', async () => {
    const phone = '+963944100003';
    const { code } = await seedInvite(phone);
    for (let i = 0; i < 5; i++) {
      const r = await post('/auth/redeem', {
        phone,
        code: 'WRONG234',
        password: 'sunbula-pass',
      }).expect(401);
      expect(r.body.error.code).toBe('INVALID_INVITE');
    }
    const invite = await t.prisma.invite.findFirstOrThrow({
      where: { accountId: await accountIdOf(phone) },
    });
    expect(invite.failedAttempts).toBe(5);

    const r = await post('/auth/redeem', { phone, code, password: 'sunbula-pass' }).expect(409);
    expect(r.body.error.code).toBe('INVITE_LOCKED');
  });

  it('locked open invite + wrong code → 401 INVALID_INVITE (state not revealed)', async () => {
    const phone = '+963944100012';
    await seedInvite(phone);
    for (let i = 0; i < 5; i++) {
      await post('/auth/redeem', { phone, code: 'WRONG234', password: 'sunbula-pass' }).expect(401);
    }
    const r = await post('/auth/redeem', {
      phone,
      code: 'WRONG234',
      password: 'sunbula-pass',
    }).expect(401);
    expect(r.body.error.code).toBe('INVALID_INVITE');
  });

  it('expired open invite + wrong code → 401 INVALID_INVITE; right code → 409 INVITE_EXPIRED', async () => {
    const phone = '+963944100013';
    const { code } = await seedInvite(phone);
    await t.prisma.invite.updateMany({
      where: { accountId: await accountIdOf(phone) },
      data: { expiresAt: new Date('2020-01-01T00:00:00Z') },
    });
    const wrong = await post('/auth/redeem', {
      phone,
      code: 'WRONG234',
      password: 'sunbula-pass',
    }).expect(401);
    expect(wrong.body.error.code).toBe('INVALID_INVITE');
    const right = await post('/auth/redeem', { phone, code, password: 'sunbula-pass' }).expect(409);
    expect(right.body.error.code).toBe('INVITE_EXPIRED');
  });

  it('a body that fails schema validation → 400 VALIDATION_FAILED', async () => {
    const r = await post('/auth/login', { password: 'sunbula-pass' }).expect(400);
    expect(r.body).toEqual({
      error: { code: 'VALIDATION_FAILED', message: expect.stringContaining('phone') },
    });
  });

  it('a too-short password is rejected without burning an attempt', async () => {
    const phone = '+963944100004';
    const { code } = await seedInvite(phone);
    const r = await post('/auth/redeem', { phone, code: 'WRONG234', password: 'short' }).expect(
      400,
    );
    expect(r.body.error.code).toBe('PASSWORD_TOO_SHORT');
    const invite = await t.prisma.invite.findFirstOrThrow({
      where: { accountId: await accountIdOf(phone) },
    });
    expect(invite.failedAttempts).toBe(0);
    await post('/auth/redeem', { phone, code, password: 'sunbula-pass' }).expect(200);
  });

  it('unknown phone and phone without an invite both → 401 INVALID_INVITE', async () => {
    const unknown = await post('/auth/redeem', {
      phone: '+963944199999',
      code: 'ABCDEFGH',
      password: 'sunbula-pass',
    }).expect(401);
    expect(unknown.body.error.code).toBe('INVALID_INVITE');

    await t.prisma.account.create({ data: { id: newId(), phone: '+963944199998' } });
    const noInvite = await post('/auth/redeem', {
      phone: '+963944199998',
      code: 'ABCDEFGH',
      password: 'sunbula-pass',
    }).expect(401);
    expect(noInvite.body.error.code).toBe('INVALID_INVITE');
  });

  it('reissuing makes the old code fail with INVITE_REVOKED', async () => {
    const phone = '+963944100005';
    const first = await seedInvite(phone);
    const second = await seedInvite(phone);
    const r = await post('/auth/redeem', {
      phone,
      code: first.code,
      password: 'sunbula-pass',
    }).expect(409);
    expect(r.body.error.code).toBe('INVITE_REVOKED');
    await post('/auth/redeem', { phone, code: second.code, password: 'sunbula-pass' }).expect(200);
  });

  it('redeem revokes existing refresh tokens', async () => {
    const phone = '+963944100006';
    const before = await seedActiveAccount(phone);
    await seedActiveAccount(phone, 'new-sunbula-pass');

    const r = await post('/auth/refresh', { refreshToken: before.refreshToken }).expect(401);
    expect(r.body.error.code).toBe('INVALID_REFRESH_TOKEN');
    const old = await post('/auth/login', { phone, password: 'sunbula-pass' }).expect(401);
    expect(old.body.error.code).toBe('INVALID_CREDENTIALS');
    await post('/auth/login', { phone, password: 'new-sunbula-pass' }).expect(200);
  });

  it('login with wrong password and unknown phone both → 401 INVALID_CREDENTIALS', async () => {
    const phone = '+963944100007';
    await seedActiveAccount(phone);
    const wrong = await post('/auth/login', { phone, password: 'not-the-pass' }).expect(401);
    const unknown = await post('/auth/login', {
      phone: '+963944188888',
      password: 'sunbula-pass',
    }).expect(401);
    expect(wrong.body.error.code).toBe('INVALID_CREDENTIALS');
    expect(unknown.body.error.code).toBe('INVALID_CREDENTIALS');
  });

  it('login to an invited account that never set a password → 401 INVALID_CREDENTIALS', async () => {
    const phone = '+963944100008';
    await seedInvite(phone);
    const r = await post('/auth/login', { phone, password: 'sunbula-pass' }).expect(401);
    expect(r.body.error.code).toBe('INVALID_CREDENTIALS');
  });

  it('refresh returns a new pair for the same account', async () => {
    const phone = '+963944100009';
    const first = await seedActiveAccount(phone);
    const r = await post('/auth/refresh', { refreshToken: first.refreshToken }).expect(200);
    expect(r.body.refreshToken).not.toBe(first.refreshToken);
    expect(jwtSub(r.body.accessToken)).toBe(await accountIdOf(phone));
  });

  it('reusing a rotated refresh token → 401 REFRESH_REUSED and the new token also stops working', async () => {
    const phone = '+963944100010';
    const first = await seedActiveAccount(phone);
    const second = await post('/auth/refresh', { refreshToken: first.refreshToken }).expect(200);

    const reused = await post('/auth/refresh', { refreshToken: first.refreshToken }).expect(401);
    expect(reused.body.error.code).toBe('REFRESH_REUSED');

    const after = await post('/auth/refresh', { refreshToken: second.body.refreshToken }).expect(
      401,
    );
    expect(after.body.error.code).toBe('INVALID_REFRESH_TOKEN');
  });

  it('logout → 204 and the refresh token stops working', async () => {
    const phone = '+963944100011';
    const tokens = await seedActiveAccount(phone);
    await post('/auth/logout', { refreshToken: tokens.refreshToken }).expect(204);
    const r = await post('/auth/refresh', { refreshToken: tokens.refreshToken }).expect(401);
    expect(r.body.error.code).toBe('INVALID_REFRESH_TOKEN');
  });

  it('whatsappUrl targets 963944123456 and contains the code', async () => {
    const invite = await seedInvite('+963944123456');
    const expected = MESSAGE_TEMPLATE.replace('{code}', invite.code).replace(
      '{APP_DOWNLOAD_URL}',
      process.env['APP_DOWNLOAD_URL'] ?? '',
    );
    expect(invite.message).toBe(expected);
    expect(invite.whatsappUrl).toBe(
      `https://wa.me/963944123456?text=${encodeURIComponent(expected)}`,
    );
    expect(decodeURIComponent(invite.whatsappUrl)).toContain(invite.code);
  });
});
