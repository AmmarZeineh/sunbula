import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Invite as InviteRow } from '@prisma/client';
import type { InviteRepository } from '../application/invite.repository.port';
import { Invite } from '../domain/invite';

function toDomain(row: InviteRow): Invite {
  return Invite.restore({
    id: row.id,
    accountId: row.accountId,
    codeHash: row.codeHash,
    expiresAt: row.expiresAt,
    failedAttempts: row.failedAttempts,
    usedAt: row.usedAt,
    revokedAt: row.revokedAt,
    issuedBy: row.issuedBy,
    createdAt: row.createdAt,
  });
}

@Injectable()
export class PrismaInviteRepository implements InviteRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  /** The newest invite that is neither used nor revoked. */
  async findActiveByAccount(accountId: string): Promise<Invite | null> {
    const row = await this.txHost.tx.invite.findFirst({
      where: { accountId, usedAt: null, revokedAt: null },
      orderBy: { createdAt: 'desc' },
    });
    return row ? toDomain(row) : null;
  }

  async findByCodeHash(codeHash: string): Promise<Invite | null> {
    const row = await this.txHost.tx.invite.findUnique({ where: { codeHash } });
    return row ? toDomain(row) : null;
  }

  async save(invite: Invite): Promise<void> {
    const data = {
      accountId: invite.accountId,
      codeHash: invite.codeHash,
      expiresAt: invite.expiresAt,
      failedAttempts: invite.failedAttempts,
      usedAt: invite.usedAt,
      revokedAt: invite.revokedAt,
      issuedBy: invite.issuedBy,
      createdAt: invite.createdAt,
    };
    await this.txHost.tx.invite.upsert({
      where: { id: invite.id },
      create: { id: invite.id, ...data },
      update: data,
    });
  }

  async revokeAllForAccount(accountId: string, at: Date): Promise<void> {
    await this.txHost.tx.invite.updateMany({
      where: { accountId, usedAt: null, revokedAt: null },
      data: { revokedAt: at },
    });
  }
}
