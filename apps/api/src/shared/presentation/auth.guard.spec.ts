import type { ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { unauthenticatedError } from '../domain/unauthenticated.error';
import { AuthGuard, type AuthenticatedRequest } from './auth.guard';
import { Public } from './public.decorator';

class OpenController {
  @Public()
  route(): void {}
}
class ClosedController {
  route(): void {}
}

function context(controller: new () => { route(): void }, request: Partial<AuthenticatedRequest>) {
  return {
    getHandler: () => controller.prototype.route,
    getClass: () => controller,
    switchToHttp: () => ({ getRequest: () => request }),
  } as unknown as ExecutionContext;
}

const verifier = {
  verify: async (token: string) => {
    if (token !== 'good') throw unauthenticatedError();
    return { accountId: 'acc-1' };
  },
};
const guard = new AuthGuard(new Reflector(), verifier);

describe('AuthGuard', () => {
  it('lets @Public() routes through without a token', async () => {
    await expect(guard.canActivate(context(OpenController, { headers: {} }))).resolves.toBe(true);
  });

  it('missing or non-Bearer header → UNAUTHENTICATED', async () => {
    for (const authorization of [undefined, 'good', 'Basic good', 'Bearer ']) {
      await expect(
        guard.canActivate(context(ClosedController, { headers: { authorization } })),
      ).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
    }
  });

  it('invalid token → UNAUTHENTICATED', async () => {
    await expect(
      guard.canActivate(context(ClosedController, { headers: { authorization: 'Bearer bad' } })),
    ).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
  });

  it('valid Bearer token sets the actor on the request', async () => {
    const request: Partial<AuthenticatedRequest> = { headers: { authorization: 'Bearer good' } };
    await expect(guard.canActivate(context(ClosedController, request))).resolves.toBe(true);
    expect(request.actor).toEqual({ accountId: 'acc-1' });
  });
});
