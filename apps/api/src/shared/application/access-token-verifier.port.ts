import type { Actor } from './actor';

export interface AccessTokenVerifier {
  /** Throws DomainError UNAUTHENTICATED when the token is missing, malformed, forged or expired. */
  verify(token: string): Promise<Actor>;
}

export const ACCESS_TOKEN_VERIFIER = Symbol('ACCESS_TOKEN_VERIFIER');
