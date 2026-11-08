import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Prisma } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type {
  AttendanceRecordRepository,
  StudentAttendance,
} from '../application/attendance-record.repository.port';
import { AttendanceRecord } from '../domain/attendance-record';

/** The `clientRecordId` of a revision snapshot (a JSON object), if it has one. */
function clientRecordIdOf(snapshot: Prisma.JsonValue): unknown {
  return snapshot !== null && typeof snapshot === 'object' && !Array.isArray(snapshot)
    ? snapshot['clientRecordId']
    : undefined;
}

// UUIDv7 ids sort by creation time; recordedAt first keeps the order explicit.
const OLDEST_FIRST = [{ recordedAt: 'asc' as const }, { id: 'asc' as const }];

@Injectable()
export class PrismaAttendanceRecordRepository implements AttendanceRecordRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async listBySession(sessionId: string): Promise<AttendanceRecord[]> {
    if (!isUuid(sessionId)) return [];
    const rows = await this.txHost.tx.attendanceRecord.findMany({
      where: { sessionId },
      orderBy: OLDEST_FIRST,
    });
    return rows.map((row) => AttendanceRecord.restore(row));
  }

  async listByStudentInMonth(studentId: string, month: string): Promise<StudentAttendance[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.attendanceRecord.findMany({
      // Session dates are local YYYY-MM-DD strings, so the prefix is the local month.
      where: { studentId, session: { date: { startsWith: `${month}-` } } },
      include: { session: { select: { circleId: true, date: true, kind: true } } },
      orderBy: [{ session: { date: 'asc' } }, ...OLDEST_FIRST],
    });
    return rows.map(({ session, ...row }) => ({
      record: AttendanceRecord.restore(row),
      circleId: session.circleId,
      date: session.date,
      kind: session.kind,
    }));
  }

  async listByClientRecordIds(clientRecordIds: readonly string[]): Promise<AttendanceRecord[]> {
    const ids = clientRecordIds.filter((id) => isUuid(id));
    if (ids.length === 0) return [];
    const rows = await this.txHost.tx.attendanceRecord.findMany({
      where: { clientRecordId: { in: ids } },
    });
    return rows.map((row) => AttendanceRecord.restore(row));
  }

  async appliedClientRecordIds(recordIds: readonly string[]): Promise<Map<string, Set<string>>> {
    const ids = recordIds.filter((id) => isUuid(id));
    const applied = new Map<string, Set<string>>();
    if (ids.length === 0) return applied;
    const add = (recordId: string, value: unknown) => {
      if (typeof value !== 'string') return;
      applied.set(recordId, (applied.get(recordId) ?? new Set()).add(value));
    };
    const records = await this.txHost.tx.attendanceRecord.findMany({
      where: { id: { in: ids }, clientRecordId: { not: null } },
      select: { id: true, clientRecordId: true },
    });
    for (const record of records) add(record.id, record.clientRecordId);
    // Offline writes that changed a record name their client id in the revision's snapshots.
    const revisions = await this.txHost.tx.revision.findMany({
      where: { entityType: 'ATTENDANCE', entityId: { in: ids } },
      select: { entityId: true, before: true, after: true },
    });
    for (const revision of revisions) {
      add(revision.entityId, clientRecordIdOf(revision.before));
      add(revision.entityId, clientRecordIdOf(revision.after));
    }
    return applied;
  }

  async save(record: AttendanceRecord): Promise<void> {
    const { id, ...data } = record.toProps();
    await this.txHost.tx.attendanceRecord.upsert({
      where: { id },
      create: { id, ...data },
      update: {
        status: data.status,
        recordedBy: data.recordedBy,
        recordedAt: data.recordedAt,
        updatedAt: data.updatedAt,
        arrivedAt: data.arrivedAt,
        clientRecordId: data.clientRecordId,
      },
    });
  }
}
