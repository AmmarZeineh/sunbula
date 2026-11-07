import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type {
  AccessReadPort,
  CircleAccess,
  MosqueAccessStatus,
  StudentPlacement,
} from '../application/access-read.port';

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

  async managerOf(mosqueId: string): Promise<string | null> {
    return (await this.findMosque(mosqueId))?.managerAccountId ?? null;
  }

  async mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null> {
    return (await this.findMosque(mosqueId))?.status ?? null;
  }

  async circle(circleId: string): Promise<CircleAccess | null> {
    if (!isUuid(circleId)) return null;
    return this.txHost.tx.circle.findUnique({
      where: { id: circleId },
      select: { mosqueId: true, teacherAccountId: true, status: true },
    });
  }

  async studentPlacement(studentId: string): Promise<StudentPlacement | null> {
    if (!isUuid(studentId)) return null;
    return this.txHost.tx.student.findUnique({
      where: { id: studentId },
      select: { currentCircleId: true, currentMosqueId: true },
    });
  }

  async isActiveGuardian(studentId: string, accountId: string): Promise<boolean> {
    if (!isUuid(studentId) || !isUuid(accountId)) return false;
    const row = await this.txHost.tx.studentGuardian.findFirst({
      where: { studentId, accountId, removedAt: null },
      select: { id: true },
    });
    return row !== null;
  }

  async enrollmentMosqueIds(studentId: string): Promise<string[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.enrollment.findMany({
      where: { studentId },
      distinct: ['mosqueId'],
      select: { mosqueId: true },
    });
    return rows.map((r) => r.mosqueId);
  }

  // A malformed id cannot name a mosque; checking it here keeps Postgres from
  // rejecting the uuid cast with a 500 when a caller forwards an unvalidated id.
  private async findMosque(
    mosqueId: string,
  ): Promise<{ managerAccountId: string; status: MosqueAccessStatus } | null> {
    if (!isUuid(mosqueId)) return null;
    return this.txHost.tx.mosque.findUnique({
      where: { id: mosqueId },
      select: { managerAccountId: true, status: true },
    });
  }
}
