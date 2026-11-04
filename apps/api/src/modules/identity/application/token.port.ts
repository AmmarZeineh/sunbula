import type { AccessTokenVerifier } from '../../../shared/application/access-token-verifier.port';

/** Short-lived access tokens (JWT); verification is also exposed to the global AuthGuard. */
export interface AccessTokenService extends AccessTokenVerifier {
  sign(accountId: string): Promise<string>;
}

export const ACCESS_TOKEN_SERVICE = Symbol('ACCESS_TOKEN_SERVICE');
