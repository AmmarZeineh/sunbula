import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type { PastPlacement, PlacementHistory } from '../application/placement-history.port';

/** Reads the students module's Enrollment table; never writes it. */
@Injectable()
export class PrismaPlacementHistory implements PlacementHistory {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async placementAt(studentId: string, at: Date): Promise<PastPlacement | null> {
    if (!isUuid(studentId)) return null;
    // A move ends one stay at the instant the next begins, so at most one covers `at`.
    return this.txHost.tx.enrollment.findFirst({
      where: {
        studentId,
        startedAt: { lte: at },
        OR: [{ endedAt: null }, { endedAt: { gt: at } }],
      },
      select: { circleId: true, mosqueId: true },
    });
  }
}
