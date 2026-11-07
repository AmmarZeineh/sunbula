import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type {
  AttendanceRecordRepository,
  StudentAttendance,
} from '../application/attendance-record.repository.port';
import { AttendanceRecord } from '../domain/attendance-record';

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

  async save(record: AttendanceRecord): Promise<void> {
    const { id, ...data } = record.toProps();
    await this.txHost.tx.attendanceRecord.upsert({
      where: { id },
      create: { id, ...data },
      update: { status: data.status, updatedAt: data.updatedAt },
    });
  }
}
