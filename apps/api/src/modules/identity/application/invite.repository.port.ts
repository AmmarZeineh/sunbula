import type { Invite } from '../domain/invite';

export interface InviteRepository {
  findActiveByAccount(accountId: string): Promise<Invite | null>;
  findByCodeHash(codeHash: string): Promise<Invite | null>;
  save(invite: Invite): Promise<void>;
  revokeAllForAccount(accountId: string, at: Date): Promise<void>;
}

export const INVITE_REPOSITORY = Symbol('INVITE_REPOSITORY');
