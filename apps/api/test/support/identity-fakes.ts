import type { PhoneNumber } from '../../src/shared/domain/phone-number';
import type { AccountRepository } from '../../src/modules/identity/application/account.repository.port';
import type { InviteRepository } from '../../src/modules/identity/application/invite.repository.port';
import type { PasswordHasher } from '../../src/modules/identity/application/password-hasher.port';
import type {
  RefreshTokenRecord,
  RefreshTokenRepository,
} from '../../src/modules/identity/application/refresh-token.repository.port';
import type { AccessTokenService } from '../../src/modules/identity/application/token.port';
import { Account } from '../../src/modules/identity/domain/account';
import type { Invite } from '../../src/modules/identity/domain/invite';

/** In-memory test doubles for identity unit tests. */
export class InMemoryAccounts implements AccountRepository {
  readonly byId = new Map<string, Account>();
  /** Account ids locked through the ForUpdate finders, so tests can check invite paths lock. */
  readonly lockedIds: string[] = [];

  add(phone: PhoneNumber, passwordHash: string | null = null): Account {
    const account = Account.create(phone);
    if (passwordHash) account.setPasswordHash(passwordHash);
    this.byId.set(account.id, account);
    return account;
  }
  async findByPhone(phone: PhoneNumber): Promise<Account | null> {
    return [...this.byId.values()].find((a) => a.phone === phone.e164) ?? null;
  }
  async findByPhoneForUpdate(phone: PhoneNumber): Promise<Account | null> {
    const account = await this.findByPhone(phone);
    if (account) this.lockedIds.push(account.id);
    return account;
  }
  async findById(id: string): Promise<Account | null> {
    return this.byId.get(id) ?? null;
  }
  async findByIds(ids: readonly string[]): Promise<Account[]> {
    return ids.flatMap((id) => this.byId.get(id) ?? []);
  }
  findByIdForUpdate(id: string): Promise<Account | null> {
    this.lockedIds.push(id);
    return this.findById(id);
  }
  async upsertByPhone(phone: PhoneNumber): Promise<Account> {
    return (await this.findByPhone(phone)) ?? this.add(phone);
  }
  async save(account: Account): Promise<void> {
    this.byId.set(account.id, account);
  }
  async listPlatformAdmins(): Promise<Account[]> {
    return [...this.byId.values()].filter((a) => a.isPlatformAdmin);
  }
}

export class InMemoryInvites implements InviteRepository {
  readonly byId = new Map<string, Invite>();

  async findActiveByAccount(accountId: string): Promise<Invite | null> {
    const open = [...this.byId.values()].filter(
      (i) => i.accountId === accountId && !i.usedAt && !i.revokedAt,
    );
    return open.at(-1) ?? null;
  }
  async findByCodeHash(codeHash: string): Promise<Invite | null> {
    return [...this.byId.values()].find((i) => i.codeHash === codeHash) ?? null;
  }
  async save(invite: Invite): Promise<void> {
    this.byId.set(invite.id, invite);
  }
  async revokeAllForAccount(accountId: string, at: Date): Promise<void> {
    for (const invite of this.byId.values()) {
      if (invite.accountId === accountId && !invite.usedAt && !invite.revokedAt) {
        invite.revoke({ now: () => at });
      }
    }
  }
}

export class InMemoryRefreshTokens implements RefreshTokenRepository {
  readonly rows: (RefreshTokenRecord & { tokenHash: string })[] = [];
  /** Simulates a concurrent request rotating the token first. */
  loseNextRotationRace = false;

  async create(token: RefreshTokenRecord & { tokenHash: string }): Promise<void> {
    this.rows.push({ ...token });
  }
  async findByHash(tokenHash: string): Promise<RefreshTokenRecord | null> {
    const row = this.rows.find((r) => r.tokenHash === tokenHash);
    return row ? { ...row } : null;
  }
  async markRotated(id: string, at: Date): Promise<boolean> {
    const row = this.rows.find((r) => r.id === id);
    if (this.loseNextRotationRace || !row || row.rotatedAt || row.revokedAt) return false;
    row.rotatedAt = at;
    return true;
  }
  async revokeFamily(family: string, at: Date): Promise<void> {
    for (const r of this.rows) if (r.family === family) r.revokedAt ??= at;
  }
  async revokeAllForAccount(accountId: string, at: Date): Promise<void> {
    for (const r of this.rows) if (r.accountId === accountId) r.revokedAt ??= at;
  }
}

export class FakeHasher implements PasswordHasher {
  readonly verified: string[] = [];
  async hash(plain: string): Promise<string> {
    return `hashed:${plain}`;
  }
  async verify(hash: string, plain: string): Promise<boolean> {
    this.verified.push(hash);
    return hash === `hashed:${plain}`;
  }
}

export class FakeAccessTokens implements AccessTokenService {
  async sign(accountId: string): Promise<string> {
    return `access:${accountId}`;
  }
  async verify(token: string): Promise<{ accountId: string }> {
    return { accountId: token.replace('access:', '') };
  }
}
