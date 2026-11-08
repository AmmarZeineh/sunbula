import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Mosque as MosqueRow } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type { ManagedMosqueSummary, MosqueRepository } from '../application/mosque.repository.port';
import { Mosque } from '../domain/mosque';

function toDomain(row: MosqueRow): Mosque {
  return Mosque.restore({
    id: row.id,
    name: row.name,
    status: row.status,
    managerAccountId: row.managerAccountId,
    createdAt: row.createdAt,
    deactivatedAt: row.deactivatedAt,
  });
}

// UUIDv7 ids sort by creation time; createdAt first keeps the order explicit.
const OLDEST_FIRST = [{ createdAt: 'asc' as const }, { id: 'asc' as const }];

@Injectable()
export class PrismaMosqueRepository implements MosqueRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<Mosque | null> {
    const row = await this.txHost.tx.mosque.findUnique({ where: { id } });
    return row ? toDomain(row) : null;
  }

  async findByIdForUpdate(id: string): Promise<Mosque | null> {
    // A malformed id names no mosque; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    // NO KEY: mosque writes never change a key, so inserts referencing the mosque (circles,
    // enrollments, sessions, records) need not wait for this lock.
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Mosque" WHERE "id" = ${id}::uuid FOR NO KEY UPDATE`;
    return locked.length > 0 ? this.findById(id) : null;
  }

  async list(): Promise<Mosque[]> {
    const rows = await this.txHost.tx.mosque.findMany({ orderBy: OLDEST_FIRST });
    return rows.map(toDomain);
  }

  async listActiveManagedBy(accountId: string): Promise<ManagedMosqueSummary[]> {
    const rows = await this.txHost.tx.mosque.findMany({
      where: { managerAccountId: accountId, status: 'ACTIVE' },
      orderBy: OLDEST_FIRST,
      select: {
        id: true,
        name: true,
        _count: {
          select: {
            circles: { where: { status: 'ACTIVE' } },
            currentStudents: { where: { status: 'ACTIVE' } },
          },
        },
      },
    });
    return rows.map((r) => ({
      mosqueId: r.id,
      mosqueName: r.name,
      activeCircleCount: r._count.circles,
      activeStudentCount: r._count.currentStudents,
    }));
  }

  async save(mosque: Mosque): Promise<void> {
    const { id, ...data } = mosque.toProps();
    await this.txHost.tx.mosque.upsert({
      where: { id },
      create: { id, ...data },
      update: {
        name: data.name,
        status: data.status,
        managerAccountId: data.managerAccountId,
        deactivatedAt: data.deactivatedAt,
      },
    });
  }
}
