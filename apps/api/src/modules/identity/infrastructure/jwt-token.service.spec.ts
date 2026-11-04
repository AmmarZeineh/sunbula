import { JwtService } from '@nestjs/jwt';
import { FixedClock } from '../../../../test/support/fixed-clock';
import { JwtTokenService } from './jwt-token.service';

const SECRET = 's'.repeat(32);

function setup() {
  const jwt = new JwtService({
    secret: SECRET,
    signOptions: { algorithm: 'HS256', expiresIn: '15m' },
    verifyOptions: { algorithms: ['HS256'] },
  });
  const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));
  return { clock, service: new JwtTokenService(jwt, clock) };
}

function header(token: string): unknown {
  return JSON.parse(Buffer.from(token.split('.')[0] ?? '', 'base64url').toString());
}

describe('JwtTokenService', () => {
  it('signs HS256 with sub = accountId and verifies back to the actor', async () => {
    const { service } = setup();
    const token = await service.sign('acc-1');
    expect(header(token)).toMatchObject({ alg: 'HS256' });
    await expect(service.verify(token)).resolves.toEqual({ accountId: 'acc-1' });
  });

  it('expires after 15 minutes', async () => {
    const { service, clock } = setup();
    const token = await service.sign('acc-1');
    clock.set(new Date('2026-11-04T10:14:59Z'));
    await expect(service.verify(token)).resolves.toEqual({ accountId: 'acc-1' });
    clock.set(new Date('2026-11-04T10:15:00Z'));
    await expect(service.verify(token)).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
  });

  it('rejects tampered, foreign-key and unsigned tokens', async () => {
    const { service, clock } = setup();
    const token = await service.sign('acc-1');
    const [h, , s] = token.split('.');
    const forgedBody = Buffer.from(JSON.stringify({ sub: 'admin', iat: 1 })).toString('base64url');
    await expect(service.verify(`${h}.${forgedBody}.${s}`)).rejects.toMatchObject({
      code: 'UNAUTHENTICATED',
    });

    const foreign = await new JwtTokenService(
      new JwtService({ secret: 'o'.repeat(32) }),
      clock,
    ).sign('acc-1');
    await expect(service.verify(foreign)).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });

    const none = Buffer.from(JSON.stringify({ alg: 'none', typ: 'JWT' })).toString('base64url');
    await expect(service.verify(`${none}.${forgedBody}.`)).rejects.toMatchObject({
      code: 'UNAUTHENTICATED',
    });
  });
});
