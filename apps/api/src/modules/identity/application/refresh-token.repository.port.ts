export interface RefreshTokenRecord {
  id: string;
  accountId: string;
  /** All tokens rotated from one login/redeem share a family. */
  family: string;
  expiresAt: Date;
  rotatedAt: Date | null;
  revokedAt: Date | null;
}

export interface RefreshTokenRepository {
  create(token: RefreshTokenRecord & { tokenHash: string }): Promise<void>;
  findByHash(tokenHash: string): Promise<RefreshTokenRecord | null>;
  /** Marks a live token rotated; false when another request rotated or revoked it first. */
  markRotated(id: string, at: Date): Promise<boolean>;
  revokeFamily(family: string, at: Date): Promise<void>;
  revokeAllForAccount(accountId: string, at: Date): Promise<void>;
}

export const REFRESH_TOKEN_REPOSITORY = Symbol('REFRESH_TOKEN_REPOSITORY');
