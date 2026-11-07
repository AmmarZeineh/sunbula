import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { AccessReadPort } from '../application/access-read.port';

@Injectable()
export class PrismaAccessReadAdapter implements AccessReadPort {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async isPlatformAdmin(accountId: string): Promise<boolean> {
    const row = await this.txHost.tx.account.findUnique({
      where: { id: accountId },
      select: { isPlatformAdmin: true },
    });
    return row?.isPlatformAdmin ?? false;
  }
}
