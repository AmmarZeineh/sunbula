import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { NotificationDirectory } from '../application/notification-directory.port';

/** Reads the students, circles and device tables; never writes them. */
@Injectable()
export class PrismaNotificationDirectory implements NotificationDirectory {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async studentName(studentId: string): Promise<string | null> {
    const row = await this.txHost.tx.student.findUnique({
      where: { id: studentId },
      select: { fullName: true },
    });
    return row?.fullName ?? null;
  }

  async circleName(circleId: string): Promise<string | null> {
    const row = await this.txHost.tx.circle.findUnique({
      where: { id: circleId },
      select: { name: true },
    });
    return row?.name ?? null;
  }

  async guardianDeviceTokens(studentId: string): Promise<string[]> {
    const rows = await this.txHost.tx.deviceToken.findMany({
      where: { account: { guardianships: { some: { studentId, removedAt: null } } } },
      select: { token: true },
      orderBy: [{ lastSeenAt: 'asc' }, { id: 'asc' }],
    });
    return rows.map((r) => r.token);
  }
}
