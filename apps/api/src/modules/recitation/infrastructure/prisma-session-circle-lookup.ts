import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type { SessionCircleLookup } from '../application/session-circle-lookup.port';

/** Reads the attendance module's Session table; never writes it. */
@Injectable()
export class PrismaSessionCircleLookup implements SessionCircleLookup {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async circleOf(sessionId: string): Promise<string | null> {
    if (!isUuid(sessionId)) return null;
    const row = await this.txHost.tx.session.findUnique({
      where: { id: sessionId },
      select: { circleId: true },
    });
    return row?.circleId ?? null;
  }

  async sessionOn(circleId: string, date: string): Promise<string | null> {
    if (!isUuid(circleId)) return null;
    const row = await this.txHost.tx.session.findUnique({
      where: { circleId_date: { circleId, date } },
      select: { id: true },
    });
    return row?.id ?? null;
  }
}
