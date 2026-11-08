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

  async wasTeacherOf(accountId: string, circleId: string, at: Date): Promise<boolean> {
    if (!isUuid(accountId) || !isUuid(circleId)) return false;
    const covering = await this.txHost.tx.circleTeacherAssignment.count({
      where: {
        circleId,
        accountId,
        startedAt: { lte: at },
        OR: [{ endedAt: null }, { endedAt: { gt: at } }],
      },
    });
    return covering > 0;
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

  async accountRolesConfinedToMosque(accountId: string, mosqueId: string): Promise<boolean> {
    if (!isUuid(accountId) || !isUuid(mosqueId)) return false;
    const tx = this.txHost.tx;
    const account = await tx.account.findUnique({
      where: { id: accountId },
      select: { isPlatformAdmin: true },
    });
    if (!account || account.isPlatformAdmin) return false;
    // Conservative: deactivated mosques and archived circles elsewhere still count as roles.
    const managesElsewhere = await tx.mosque.count({
      where: { managerAccountId: accountId, id: { not: mosqueId } },
    });
    if (managesElsewhere > 0) return false;
    const teachesElsewhere = await tx.circle.count({
      where: { teacherAccountId: accountId, mosqueId: { not: mosqueId } },
    });
    if (teachesElsewhere > 0) return false;
    // `not` alone would skip students without a mosque, so null is listed explicitly.
    const guardsElsewhere = await tx.studentGuardian.count({
      where: {
        accountId,
        removedAt: null,
        student: { OR: [{ currentMosqueId: null }, { currentMosqueId: { not: mosqueId } }] },
      },
    });
    return guardsElsewhere === 0;
  }

  async accountIsStaff(accountId: string): Promise<boolean> {
    if (!isUuid(accountId)) return false;
    const tx = this.txHost.tx;
    const managed = await tx.mosque.count({ where: { managerAccountId: accountId } });
    if (managed > 0) return true;
    return (await tx.circle.count({ where: { teacherAccountId: accountId } })) > 0;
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
