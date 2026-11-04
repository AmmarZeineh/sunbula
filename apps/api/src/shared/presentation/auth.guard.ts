import { Inject, Injectable, type CanActivate, type ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import {
  ACCESS_TOKEN_VERIFIER,
  type AccessTokenVerifier,
} from '../application/access-token-verifier.port';
import type { Actor } from '../application/actor';
import { unauthenticatedError } from '../domain/unauthenticated.error';
import { IS_PUBLIC } from './public.decorator';

export type AuthenticatedRequest = Request & { actor?: Actor };

/** Global guard: every route needs a valid Bearer access token unless marked @Public(). */
@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(ACCESS_TOKEN_VERIFIER) private readonly verifier: AccessTokenVerifier,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean | undefined>(IS_PUBLIC, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const [scheme, token] = (request.headers.authorization ?? '').split(' ');
    if (scheme !== 'Bearer' || !token) throw unauthenticatedError();
    request.actor = await this.verifier.verify(token);
    return true;
  }
}
