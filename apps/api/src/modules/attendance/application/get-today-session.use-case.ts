import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import { LocalDate } from '../../../shared/domain/local-date';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { type Session, isScheduledOn } from '../domain/session';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
} from './attendance-record.repository.port';
import { ATTENDANCE_ROSTER, type AttendanceRoster } from './attendance-roster.port';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

export interface TodaySession {
  /** Today in Asia/Damascus. */
  date: LocalDate;
  /** Today's weekday is one of the circle's schedule days. */
  scheduled: boolean;
  session: Session | null;
  /** The circle's current students; `status` only when recorded in today's session. */
  students: { id: string; fullName: string; status?: AttendanceStatus }[];
}

/** The circle's teacher or its mosque's manager; a read, so allowed in a deactivated mosque. */
@Injectable()
export class GetTodaySessionUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    @Inject(ATTENDANCE_RECORD_REPOSITORY) private readonly records: AttendanceRecordRepository,
    @Inject(ATTENDANCE_ROSTER) private readonly roster: AttendanceRoster,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(actor: Actor, circleId: string): Promise<TodaySession> {
    await this.access.assertCanTeach(actor, circleId);
    const circle = await this.circles.findById(circleId);
    if (!circle) throw circleNotFound();
    const today = LocalDate.today(this.clock);
    const session = await this.sessions.findByCircleAndDate(circle.id, today.iso);
    const records = session ? await this.records.listBySession(session.id) : [];
    const statusOf = new Map(records.map((record) => [record.studentId, record.status]));
    const students = (await this.roster.currentStudents(circle.id)).map((student) => {
      const status = statusOf.get(student.id);
      return status === undefined ? { ...student } : { ...student, status };
    });
    return { date: today, scheduled: isScheduledOn(circle.scheduleDays, today), session, students };
  }
}
