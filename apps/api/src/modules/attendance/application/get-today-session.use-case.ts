import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { LocalDate } from '../../../shared/domain/local-date';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { isScheduledOn } from '../domain/session';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
} from './attendance-record.repository.port';
import { ATTENDANCE_ROSTER, type AttendanceRoster } from './attendance-roster.port';
import { type SessionSheet, withStatuses } from './session-sheet';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

/**
 * Today's sheet (Asia/Damascus): today's session if opened, and the circle's current students.
 * The circle's teacher or its mosque's manager; a read, so allowed in a deactivated mosque.
 */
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

  async execute(actor: Actor, circleId: string): Promise<SessionSheet> {
    await this.access.assertCanTeach(actor, circleId);
    const circle = await this.circles.findById(circleId);
    if (!circle) throw circleNotFound();
    const today = LocalDate.today(this.clock);
    const session = await this.sessions.findByCircleAndDate(circle.id, today.iso);
    const records = session ? await this.records.listBySession(session.id) : [];
    const statusOf = new Map(records.map((record) => [record.studentId, record.status]));
    const students = withStatuses(await this.roster.currentStudents(circle.id), statusOf);
    return { date: today, scheduled: isScheduledOn(circle.scheduleDays, today), session, students };
  }
}
