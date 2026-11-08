import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { newId } from '../../../shared/domain/ids';
import type {
  DeviceRegistration,
  DeviceTokenRepository,
} from '../application/device-token.repository.port';

@Injectable()
export class PrismaDeviceTokenRepository implements DeviceTokenRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  /** A native INSERT … ON CONFLICT ("token"): concurrent registrations of a token cannot clash. */
  async register(r: DeviceRegistration): Promise<void> {
    await this.txHost.tx.deviceToken.upsert({
      where: { token: r.token },
      create: {
        id: newId(),
        accountId: r.accountId,
        token: r.token,
        platform: r.platform,
        lastSeenAt: r.lastSeenAt,
      },
      update: { accountId: r.accountId, platform: r.platform, lastSeenAt: r.lastSeenAt },
    });
  }

  async removeOwned(accountId: string, token: string): Promise<void> {
    await this.txHost.tx.deviceToken.deleteMany({ where: { accountId, token } });
  }

  async removeTokens(tokens: readonly string[]): Promise<void> {
    await this.txHost.tx.deviceToken.deleteMany({ where: { token: { in: [...tokens] } } });
  }
}
