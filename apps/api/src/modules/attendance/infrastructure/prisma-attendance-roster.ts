import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type { LocalDate } from '../../../shared/domain/local-date';
import type {
  AttendanceRoster,
  DatedRosterStudent,
  RosterStudent,
} from '../application/attendance-roster.port';
import type { CircleEnrollment } from '../domain/circle-enrollment';

/** Reads (and row-locks) the students module's Student and Enrollment tables; never writes them. */
@Injectable()
export class PrismaAttendanceRoster implements AttendanceRoster {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async currentStudents(circleId: string): Promise<RosterStudent[]> {
    if (!isUuid(circleId)) return [];
    return this.txHost.tx.student.findMany({
      where: { currentCircleId: circleId, status: 'ACTIVE' },
      orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
      select: { id: true, fullName: true },
    });
  }

  async studentsEnrolledOn(circleId: string, date: LocalDate): Promise<DatedRosterStudent[]> {
    if (!isUuid(circleId)) return [];
    // Covers the date: started before the next local day began, not ended before this one did.
    return this.txHost.tx.student.findMany({
      where: {
        enrollments: {
          some: {
            circleId,
            startedAt: { lt: date.addDays(1).startInstant() },
            OR: [{ endedAt: null }, { endedAt: { gte: date.startInstant() } }],
          },
        },
      },
      orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
      select: { id: true, fullName: true, status: true, currentMosqueId: true },
    });
  }

  async lockStudents(studentIds: readonly string[]): Promise<void> {
    const ids = [...new Set(studentIds.filter((id) => isUuid(id)))].sort();
    if (ids.length === 0) return;
    // The locks are taken in id order (the sort runs below the row locking).
    await this.txHost.tx.$queryRaw`
      SELECT "id" FROM "Student" WHERE "id" = ANY(${ids}::uuid[]) ORDER BY "id" FOR UPDATE`;
  }

  async enrollmentsInCircle(
    circleId: string,
    studentIds: readonly string[],
  ): Promise<CircleEnrollment[]> {
    const ids = studentIds.filter((id) => isUuid(id));
    if (!isUuid(circleId) || ids.length === 0) return [];
    const rows = await this.txHost.tx.enrollment.findMany({
      where: { circleId, studentId: { in: ids } },
      select: {
        studentId: true,
        startedAt: true,
        endedAt: true,
        student: { select: { status: true, currentMosqueId: true } },
      },
    });
    return rows.map((row) => ({
      studentId: row.studentId,
      studentStatus: row.student.status,
      studentCurrentMosqueId: row.student.currentMosqueId,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
    }));
  }
}
