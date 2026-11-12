import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Circle as CircleRow } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type { CircleRepository, TaughtCircle } from '../application/circle.repository.port';
import { Circle } from '../domain/circle';

function toDomain(row: CircleRow): Circle {
  return Circle.restore({
    id: row.id,
    mosqueId: row.mosqueId,
    name: row.name,
    teacherAccountId: row.teacherAccountId,
    scheduleDays: row.scheduleDays,
    status: row.status,
    createdAt: row.createdAt,
    archivedAt: row.archivedAt,
  });
}

// UUIDv7 ids sort by creation time; createdAt first keeps the order explicit.
const OLDEST_FIRST = [{ createdAt: 'asc' as const }, { id: 'asc' as const }];

@Injectable()
export class PrismaCircleRepository implements CircleRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<Circle | null> {
    // A malformed id cannot name a circle; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    const row = await this.txHost.tx.circle.findUnique({ where: { id } });
    return row ? toDomain(row) : null;
  }

  async findByIdForUpdate(id: string): Promise<Circle | null> {
    if (!isUuid(id)) return null;
    // NO KEY: circle writes never change a key, so inserts referencing the circle (enrollments,
    // sessions, records) need not wait for this lock.
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Circle" WHERE "id" = ${id}::uuid FOR NO KEY UPDATE`;
    // Read after the lock is granted, so the state is the one the previous writer committed.
    return locked.length > 0 ? this.findById(id) : null;
  }

  async listByMosque(mosqueId: string, options: { includeArchived: boolean }): Promise<Circle[]> {
    const rows = await this.txHost.tx.circle.findMany({
      where: { mosqueId, ...(options.includeArchived ? {} : { status: 'ACTIVE' as const }) },
      orderBy: OLDEST_FIRST,
    });
    return rows.map(toDomain);
  }

  async listActiveTaughtBy(accountId: string): Promise<TaughtCircle[]> {
    const rows = await this.txHost.tx.circle.findMany({
      where: { teacherAccountId: accountId, status: 'ACTIVE', mosque: { status: 'ACTIVE' } },
      orderBy: OLDEST_FIRST,
      select: {
        id: true,
        name: true,
        mosqueId: true,
        scheduleDays: true,
        mosque: { select: { name: true } },
      },
    });
    return rows.map((r) => ({
      circleId: r.id,
      circleName: r.name,
      mosqueId: r.mosqueId,
      mosqueName: r.mosque.name,
      scheduleDays: r.scheduleDays,
    }));
  }

  async hasActiveStudents(circleId: string): Promise<boolean> {
    const count = await this.txHost.tx.student.count({
      where: { currentCircleId: circleId, status: 'ACTIVE' },
    });
    return count > 0;
  }

  async save(circle: Circle): Promise<void> {
    const { id, ...data } = circle.toProps();
    await this.txHost.tx.circle.upsert({
      where: { id },
      create: { id, ...data },
      update: {
        name: data.name,
        teacherAccountId: data.teacherAccountId,
        scheduleDays: data.scheduleDays,
        status: data.status,
        archivedAt: data.archivedAt,
      },
    });
  }
}
