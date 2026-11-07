import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type {
  GuardedStudent,
  GuardianView,
  GuardianshipRepository,
} from '../application/guardianship.repository.port';
import { Guardianship } from '../domain/guardianship';

const OLDEST_FIRST = [{ addedAt: 'asc' as const }, { id: 'asc' as const }];

@Injectable()
export class PrismaGuardianshipRepository implements GuardianshipRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findActive(studentId: string, accountId: string): Promise<Guardianship | null> {
    // Malformed ids name nothing; avoids a 500 from the uuid cast.
    if (!isUuid(studentId) || !isUuid(accountId)) return null;
    const row = await this.txHost.tx.studentGuardian.findFirst({
      where: { studentId, accountId, removedAt: null },
    });
    return row ? Guardianship.restore(row) : null;
  }

  async countActive(studentId: string): Promise<number> {
    return this.txHost.tx.studentGuardian.count({ where: { studentId, removedAt: null } });
  }

  async listActiveWithAccounts(studentId: string): Promise<GuardianView[]> {
    const rows = await this.txHost.tx.studentGuardian.findMany({
      where: { studentId, removedAt: null },
      orderBy: OLDEST_FIRST,
      select: {
        accountId: true,
        addedAt: true,
        account: { select: { phone: true, fullName: true } },
      },
    });
    return rows.map((r) => ({
      accountId: r.accountId,
      phone: r.account.phone,
      fullName: r.account.fullName,
      addedAt: r.addedAt,
    }));
  }

  async listActiveStudentsOf(accountId: string): Promise<GuardedStudent[]> {
    const rows = await this.txHost.tx.studentGuardian.findMany({
      where: { accountId, removedAt: null },
      orderBy: OLDEST_FIRST,
      select: {
        student: {
          select: { id: true, fullName: true, currentMosque: { select: { name: true } } },
        },
      },
    });
    return rows.map(({ student }) => ({
      studentId: student.id,
      studentName: student.fullName,
      mosqueName: student.currentMosque?.name ?? null,
    }));
  }

  async save(guardianship: Guardianship): Promise<void> {
    const { id, ...data } = guardianship.toProps();
    await this.txHost.tx.studentGuardian.upsert({
      where: { id },
      create: { id, ...data },
      update: { removedAt: data.removedAt },
    });
  }
}
