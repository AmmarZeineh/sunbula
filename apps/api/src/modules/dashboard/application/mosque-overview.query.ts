import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { LocalDate } from '../../../shared/domain/local-date';
import { MUSHAF_INDEX, type MushafIndex } from '../../quran';
import { LocalMonth } from '../domain/local-month';
import { countRecitedPages } from '../domain/recited-pages';
import {
  DASHBOARD_READ,
  type CircleRecitation,
  type DashboardReadPort,
} from './dashboard-read.port';

export interface CircleOverview {
  circleId: string;
  name: string;
  teacherName: string | null;
  teacherPhone: string;
  studentCount: number;
  attendanceRate: number | null;
  pagesRecited: number;
}

export interface MosqueOverview {
  month: string;
  circles: CircleOverview[];
}

/**
 * Per active circle of the mosque, for one local month (the current one by default): current
 * active students, attendance rate of the month's sessions, and distinct (student, page) pairs
 * of passing recitations recorded in the month. Manager of the mosque only (reads are allowed
 * on a deactivated mosque).
 */
@Injectable()
export class MosqueOverviewQuery {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(DASHBOARD_READ) private readonly read: DashboardReadPort,
    @Inject(MUSHAF_INDEX) private readonly mushaf: MushafIndex,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(actor: Actor, mosqueId: string, month?: string): Promise<MosqueOverview> {
    await this.access.assertManagerOf(actor, mosqueId);
    const window =
      month === undefined ? LocalMonth.of(LocalDate.today(this.clock)) : LocalMonth.parse(month);
    const circles = await this.read.activeCircles(mosqueId);
    const circleIds = circles.map((circle) => circle.id);
    const [studentCounts, attendance, recitations] = await Promise.all([
      this.read.activeStudentCounts(mosqueId, circleIds),
      this.read.attendanceCounts(mosqueId, circleIds, {
        from: window.firstDay.iso,
        to: window.nextFirstDay.addDays(-1).iso,
      }),
      this.read.passingRecitations(mosqueId, circleIds, {
        from: window.startInstant,
        to: window.endInstant,
      }),
    ]);
    const attendanceByCircle = new Map(attendance.map((counts) => [counts.circleId, counts]));
    const recitationsByCircle = groupBy(recitations, (recitation) => recitation.circleId);
    return {
      month: window.iso,
      circles: circles.map((circle) => {
        const counts = attendanceByCircle.get(circle.id);
        return {
          circleId: circle.id,
          name: circle.name,
          teacherName: circle.teacherName,
          teacherPhone: circle.teacherPhone,
          studentCount: studentCounts.get(circle.id) ?? 0,
          attendanceRate:
            counts === undefined || counts.total === 0 ? null : counts.attended / counts.total,
          pagesRecited: countRecitedPages(recitationsByCircle.get(circle.id) ?? [], this.mushaf),
        };
      }),
    };
  }
}

function groupBy(
  items: readonly CircleRecitation[],
  key: (item: CircleRecitation) => string,
): Map<string, CircleRecitation[]> {
  const groups = new Map<string, CircleRecitation[]>();
  for (const item of items) {
    const group = groups.get(key(item));
    if (group) group.push(item);
    else groups.set(key(item), [item]);
  }
  return groups;
}
