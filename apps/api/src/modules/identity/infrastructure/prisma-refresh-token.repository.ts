import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type {
  RefreshTokenRecord,
  RefreshTokenRepository,
} from '../application/refresh-token.repository.port';

@Injectable()
export class PrismaRefreshTokenRepository implements RefreshTokenRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async create(token: RefreshTokenRecord & { tokenHash: string }): Promise<void> {
    await this.txHost.tx.refreshToken.create({ data: token });
  }

  findByHash(tokenHash: string): Promise<RefreshTokenRecord | null> {
    return this.txHost.tx.refreshToken.findUnique({
      where: { tokenHash },
      select: {
        id: true,
        accountId: true,
        family: true,
        expiresAt: true,
        rotatedAt: true,
        revokedAt: true,
      },
    });
  }

  async markRotated(id: string, at: Date): Promise<boolean> {
    const { count } = await this.txHost.tx.refreshToken.updateMany({
      where: { id, rotatedAt: null, revokedAt: null },
      data: { rotatedAt: at },
    });
    return count === 1;
  }

  async revokeFamily(family: string, at: Date): Promise<void> {
    await this.txHost.tx.refreshToken.updateMany({
      where: { family, revokedAt: null },
      data: { revokedAt: at },
    });
  }

  async revokeAllForAccount(accountId: string, at: Date): Promise<void> {
    await this.txHost.tx.refreshToken.updateMany({
      where: { accountId, revokedAt: null },
      data: { revokedAt: at },
    });
  }
}
