import type {
  ActiveCircle,
  ActiveStudent,
  CircleAttendanceCounts,
  CircleRecitation,
  DashboardReadPort,
  DateRange,
} from '../../src/modules/dashboard/application/dashboard-read.port';
import type { AyahRange } from '../../src/modules/quran';
import type { AttendanceStatus, Grade } from '../../src/shared/domain/labels.ar';

export interface FakeCircle extends ActiveCircle {
  mosqueId: string;
}
export interface FakeStudent extends ActiveStudent {
  mosqueId: string;
  circleId: string;
}
export interface FakeRecitation {
  mosqueId: string;
  circleId: string;
  studentId: string;
  range: AyahRange;
  grade: Grade;
  recordedAt: Date;
}
export interface FakeAttendance {
  mosqueId: string;
  circleId: string;
  studentId: string;
  date: string;
  status: AttendanceStatus;
}
export interface FakeSession {
  circleId: string;
  date: string;
}

const inRange = (date: string, range: DateRange) => date >= range.from && date <= range.to;

/** In-memory DashboardReadPort over hand-seeded rows; only ACTIVE rows are seeded. */
export class InMemoryDashboardRead implements DashboardReadPort {
  circles: FakeCircle[] = [];
  students: FakeStudent[] = [];
  recitations: FakeRecitation[] = [];
  attendance: FakeAttendance[] = [];
  sessions: FakeSession[] = [];

  async activeCircles(mosqueId: string): Promise<ActiveCircle[]> {
    return this.circles
      .filter((circle) => circle.mosqueId === mosqueId)
      .map(({ mosqueId: _mosqueId, ...circle }) => circle);
  }

  async activeStudentCounts(
    mosqueId: string,
    circleIds: readonly string[],
  ): Promise<Map<string, number>> {
    const counts = new Map<string, number>();
    for (const student of this.students) {
      if (student.mosqueId === mosqueId && circleIds.includes(student.circleId)) {
        counts.set(student.circleId, (counts.get(student.circleId) ?? 0) + 1);
      }
    }
    return counts;
  }

  async attendanceCounts(
    mosqueId: string,
    circleIds: readonly string[],
    dates: DateRange,
  ): Promise<CircleAttendanceCounts[]> {
    const counts = new Map<string, CircleAttendanceCounts>();
    for (const record of this.attendance) {
      if (record.mosqueId !== mosqueId || !circleIds.includes(record.circleId)) continue;
      if (!inRange(record.date, dates)) continue;
      const entry = counts.get(record.circleId) ?? {
        circleId: record.circleId,
        attended: 0,
        total: 0,
      };
      entry.total++;
      if (record.status === 'PRESENT' || record.status === 'LATE') entry.attended++;
      counts.set(record.circleId, entry);
    }
    return [...counts.values()];
  }

  async passingRecitations(
    mosqueId: string,
    circleIds: readonly string[],
    recordedIn: { from: Date; to: Date },
  ): Promise<CircleRecitation[]> {
    return this.recitations
      .filter(
        (r) =>
          r.mosqueId === mosqueId &&
          circleIds.includes(r.circleId) &&
          r.grade !== 'REPEAT' &&
          r.recordedAt >= recordedIn.from &&
          r.recordedAt < recordedIn.to,
      )
      .map((r) => ({ circleId: r.circleId, studentId: r.studentId, range: r.range }));
  }

  async activeStudents(mosqueId: string): Promise<ActiveStudent[]> {
    return this.students
      .filter((student) => student.mosqueId === mosqueId)
      .map(({ id, fullName, circleName, enrollmentStartedAt }) => ({
        id,
        fullName,
        circleName,
        enrollmentStartedAt,
      }));
  }

  async lastRecitationTimes(
    mosqueId: string,
    studentIds: readonly string[],
  ): Promise<Map<string, Date>> {
    const last = new Map<string, Date>();
    for (const r of this.recitations) {
      if (r.mosqueId !== mosqueId || !studentIds.includes(r.studentId)) continue;
      const current = last.get(r.studentId);
      if (current === undefined || r.recordedAt > current) last.set(r.studentId, r.recordedAt);
    }
    return last;
  }

  async absenceCounts(
    mosqueId: string,
    studentIds: readonly string[],
    dates: DateRange,
  ): Promise<Map<string, number>> {
    const counts = new Map<string, number>();
    for (const record of this.attendance) {
      if (record.mosqueId !== mosqueId || !studentIds.includes(record.studentId)) continue;
      if (record.status !== 'ABSENT' || !inRange(record.date, dates)) continue;
      counts.set(record.studentId, (counts.get(record.studentId) ?? 0) + 1);
    }
    return counts;
  }

  async sessionDates(
    circleIds: readonly string[],
    dates: DateRange,
  ): Promise<Map<string, Set<string>>> {
    const result = new Map<string, Set<string>>();
    for (const session of this.sessions) {
      if (!circleIds.includes(session.circleId) || !inRange(session.date, dates)) continue;
      const set = result.get(session.circleId) ?? new Set<string>();
      set.add(session.date);
      result.set(session.circleId, set);
    }
    return result;
  }
}
