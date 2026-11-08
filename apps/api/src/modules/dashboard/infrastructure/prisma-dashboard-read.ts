import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type {
  ActiveCircle,
  ActiveStudent,
  CircleAttendanceCounts,
  CircleRecitation,
  DashboardReadPort,
  DateRange,
} from '../application/dashboard-read.port';

/**
 * Reads the circles, students, attendance, and recitation tables; never writes them. Each query
 * is bounded by the mosque and, where it applies, the date window: none runs per student.
 */
@Injectable()
export class PrismaDashboardRead implements DashboardReadPort {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async activeCircles(mosqueId: string): Promise<ActiveCircle[]> {
    const rows = await this.txHost.tx.circle.findMany({
      where: { mosqueId, status: 'ACTIVE' },
      orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
      select: {
        id: true,
        name: true,
        scheduleDays: true,
        createdAt: true,
        teacher: { select: { phone: true, fullName: true } },
      },
    });
    return rows.map(({ teacher, ...circle }) => ({
      ...circle,
      teacherPhone: teacher.phone,
      teacherName: teacher.fullName,
    }));
  }

  async activeStudentCounts(
    mosqueId: string,
    circleIds: readonly string[],
  ): Promise<Map<string, number>> {
    if (circleIds.length === 0) return new Map();
    const groups = await this.txHost.tx.student.groupBy({
      by: ['currentCircleId'],
      where: {
        currentMosqueId: mosqueId,
        currentCircleId: { in: [...circleIds] },
        status: 'ACTIVE',
      },
      _count: { _all: true },
    });
    return new Map(
      groups.flatMap((group) =>
        group.currentCircleId === null ? [] : [[group.currentCircleId, group._count._all]],
      ),
    );
  }

  async attendanceCounts(
    mosqueId: string,
    circleIds: readonly string[],
    dates: DateRange,
  ): Promise<CircleAttendanceCounts[]> {
    if (circleIds.length === 0) return [];
    return this.txHost.tx.$queryRaw<CircleAttendanceCounts[]>`
      SELECT s."circleId"::text AS "circleId",
             (COUNT(*) FILTER (WHERE a."status" IN ('PRESENT', 'LATE')))::int AS "attended",
             COUNT(*)::int AS "total"
      FROM "AttendanceRecord" a
      JOIN "Session" s ON s."id" = a."sessionId"
      WHERE a."mosqueId" = ${mosqueId}::uuid
        AND s."circleId" = ANY(${[...circleIds]}::uuid[])
        AND s."date" >= ${dates.from}
        AND s."date" <= ${dates.to}
      GROUP BY s."circleId"`;
  }

  async passingRecitations(
    mosqueId: string,
    circleIds: readonly string[],
    recordedIn: { from: Date; to: Date },
  ): Promise<CircleRecitation[]> {
    if (circleIds.length === 0) return [];
    const rows = await this.txHost.tx.recitation.findMany({
      where: {
        mosqueId,
        circleId: { in: [...circleIds] },
        grade: { not: 'REPEAT' },
        recordedAt: { gte: recordedIn.from, lt: recordedIn.to },
      },
      distinct: ['circleId', 'studentId', 'fromSurah', 'fromAyah', 'toSurah', 'toAyah'],
      select: {
        circleId: true,
        studentId: true,
        fromSurah: true,
        fromAyah: true,
        toSurah: true,
        toAyah: true,
      },
    });
    return rows.map((row) => ({
      circleId: row.circleId,
      studentId: row.studentId,
      range: {
        from: { surah: row.fromSurah, ayah: row.fromAyah },
        to: { surah: row.toSurah, ayah: row.toAyah },
      },
    }));
  }

  async activeStudents(mosqueId: string): Promise<ActiveStudent[]> {
    const rows = await this.txHost.tx.student.findMany({
      where: { currentMosqueId: mosqueId, status: 'ACTIVE', currentCircleId: { not: null } },
      select: {
        id: true,
        fullName: true,
        currentCircle: { select: { name: true } },
        // All of them: whether a move or a transfer came before decides the stay's start.
        enrollments: { select: { mosqueId: true, startedAt: true, endedAt: true } },
      },
    });
    return rows.map((row) => ({
      id: row.id,
      fullName: row.fullName,
      circleName: row.currentCircle?.name ?? '',
      enrollments: row.enrollments,
    }));
  }

  async lastRecitationTimes(
    mosqueId: string,
    studentIds: readonly string[],
  ): Promise<Map<string, Date>> {
    if (studentIds.length === 0) return new Map();
    const groups = await this.txHost.tx.recitation.groupBy({
      by: ['studentId'],
      where: { mosqueId, studentId: { in: [...studentIds] } },
      _max: { recordedAt: true },
    });
    return new Map(
      groups.flatMap((group) =>
        group._max.recordedAt === null ? [] : [[group.studentId, group._max.recordedAt]],
      ),
    );
  }

  async absenceCounts(
    mosqueId: string,
    studentIds: readonly string[],
    dates: DateRange,
  ): Promise<Map<string, number>> {
    if (studentIds.length === 0) return new Map();
    const groups = await this.txHost.tx.attendanceRecord.groupBy({
      by: ['studentId'],
      where: {
        mosqueId,
        studentId: { in: [...studentIds] },
        status: 'ABSENT',
        session: { date: { gte: dates.from, lte: dates.to } },
      },
      _count: { _all: true },
    });
    return new Map(groups.map((group) => [group.studentId, group._count._all]));
  }

  async sessionDates(
    circleIds: readonly string[],
    dates: DateRange,
  ): Promise<Map<string, Set<string>>> {
    if (circleIds.length === 0) return new Map();
    const rows = await this.txHost.tx.session.findMany({
      where: { circleId: { in: [...circleIds] }, date: { gte: dates.from, lte: dates.to } },
      select: { circleId: true, date: true },
    });
    const result = new Map<string, Set<string>>();
    for (const row of rows) {
      const set = result.get(row.circleId) ?? new Set<string>();
      set.add(row.date);
      result.set(row.circleId, set);
    }
    return result;
  }
}
