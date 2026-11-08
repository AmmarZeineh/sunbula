import { createParamDecorator, type ExecutionContext } from '@nestjs/common';
import type { Actor } from '../application/actor';
import { unauthenticatedError } from '../domain/unauthenticated.error';
import type { AuthenticatedRequest } from './auth.guard';

/** The Actor set by AuthGuard; only valid on non-public routes. */
export const CurrentActor = createParamDecorator((_: unknown, context: ExecutionContext): Actor => {
  const actor = context.switchToHttp().getRequest<AuthenticatedRequest>().actor;
  if (!actor) throw unauthenticatedError();
  return actor;
});
