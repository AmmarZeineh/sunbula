import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { LocalDate } from '../../../shared/domain/local-date';
import {
  absenceWindow,
  isFrequentlyAbsent,
  isWithoutRecitation,
  missedSessionDates,
  missedSessionWindow,
  mosqueStayStartedAt,
} from '../domain/attention-rules';
import { DASHBOARD_READ, type DashboardReadPort } from './dashboard-read.port';

export interface NeedsAttention {
  studentsWithoutRecitation: {
    studentId: string;
    name: string;
    circleName: string;
    lastRecitationAt: Date | null;
  }[];
  frequentAbsences: { studentId: string; name: string; circleName: string; absences: number }[];
  missedSessions: { circleId: string; name: string; date: string }[];
}

const byName = (a: { name: string; id: string }, b: { name: string; id: string }) =>
  a.name.localeCompare(b.name, 'ar') || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0);

/**
 * What the mosque's manager should look at today (see attention-rules.ts), over the mosque's
 * current active students and active circles, counting only records made in this mosque.
 * Manager of the mosque only (reads are allowed on a deactivated mosque).
 */
@Injectable()
export class NeedsAttentionQuery {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(DASHBOARD_READ) private readonly read: DashboardReadPort,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(actor: Actor, mosqueId: string): Promise<NeedsAttention> {
    await this.access.assertManagerOf(actor, mosqueId);
    const today = LocalDate.today(this.clock);
    const absences = absenceWindow(today);
    const lookback = missedSessionWindow(today);

    const [students, circles] = await Promise.all([
      this.read.activeStudents(mosqueId),
      this.read.activeCircles(mosqueId),
    ]);
    const studentIds = students.map((student) => student.id);
    const [lastRecitations, absenceCounts, sessionDates] = await Promise.all([
      this.read.lastRecitationTimes(mosqueId, studentIds),
      this.read.absenceCounts(mosqueId, studentIds, {
        from: absences.from.iso,
        to: absences.to.iso,
      }),
      this.read.sessionDates(
        circles.map((circle) => circle.id),
        { from: lookback.from.iso, to: lookback.to.iso },
      ),
    ]);

    const studentsWithoutRecitation = students
      .map((student) => ({ student, lastRecitationAt: lastRecitations.get(student.id) ?? null }))
      .filter(({ student, lastRecitationAt }) =>
        isWithoutRecitation(
          { lastRecitationAt, stayStartedAt: mosqueStayStartedAt(student.enrollments, mosqueId) },
          today,
        ),
      )
      .sort(
        (a, b) =>
          neverFirstThenOldest(a.lastRecitationAt, b.lastRecitationAt) ||
          byName(
            { name: a.student.fullName, id: a.student.id },
            { name: b.student.fullName, id: b.student.id },
          ),
      )
      .map(({ student, lastRecitationAt }) => ({
        studentId: student.id,
        name: student.fullName,
        circleName: student.circleName,
        lastRecitationAt,
      }));

    const frequentAbsences = students
      .map((student) => ({ student, absences: absenceCounts.get(student.id) ?? 0 }))
      .filter(({ absences: count }) => isFrequentlyAbsent(count))
      .sort(
        (a, b) =>
          b.absences - a.absences ||
          byName(
            { name: a.student.fullName, id: a.student.id },
            { name: b.student.fullName, id: b.student.id },
          ),
      )
      .map(({ student, absences: count }) => ({
        studentId: student.id,
        name: student.fullName,
        circleName: student.circleName,
        absences: count,
      }));

    const missedSessions = circles
      .flatMap((circle) =>
        missedSessionDates(circle, sessionDates.get(circle.id) ?? new Set(), today).map((date) => ({
          circleId: circle.id,
          name: circle.name,
          date: date.iso,
        })),
      )
      .sort(
        (a, b) =>
          (a.date < b.date ? 1 : a.date > b.date ? -1 : 0) ||
          byName({ name: a.name, id: a.circleId }, { name: b.name, id: b.circleId }),
      );

    return { studentsWithoutRecitation, frequentAbsences, missedSessions };
  }
}

/** Ascending by instant, with null (never) before any instant and equal to another null. */
function neverFirstThenOldest(a: Date | null, b: Date | null): number {
  if (a === null || b === null) return (a === null ? 0 : 1) - (b === null ? 0 : 1);
  return a.getTime() - b.getTime();
}
