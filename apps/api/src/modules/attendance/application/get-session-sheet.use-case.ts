import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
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
 * The circle's sheet for any local date, to review or correct a past session or to backdate a
 * missed one: the session if opened, and the students who were in the circle that day as far as
 * the sheet can still change for them: those with a record in the session (corrections), and
 * those who are still ACTIVE in the circle's mosque (new records; PUT /sessions/:id/attendance
 * refuses everyone else). Teacher or manager under assertCanReadCircle (the manager also of an
 * archived circle); a read, so allowed in a deactivated mosque.
 */
@Injectable()
export class GetSessionSheetUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    @Inject(ATTENDANCE_RECORD_REPOSITORY) private readonly records: AttendanceRecordRepository,
    @Inject(ATTENDANCE_ROSTER) private readonly roster: AttendanceRoster,
  ) {}

  async execute(actor: Actor, circleId: string, rawDate: string): Promise<SessionSheet> {
    await this.access.assertCanReadCircle(actor, circleId);
    const circle = await this.circles.findById(circleId);
    if (!circle) throw circleNotFound();
    const date = LocalDate.parse(rawDate);
    const session = await this.sessions.findByCircleAndDate(circle.id, date.iso);
    const records = session ? await this.records.listBySession(session.id) : [];
    const statusOf = new Map(records.map((record) => [record.studentId, record.status]));
    const enrolled = await this.roster.studentsEnrolledOn(circle.id, date);
    const onSheet = enrolled.filter(
      (student) =>
        statusOf.has(student.id) ||
        (student.status === 'ACTIVE' && student.currentMosqueId === circle.mosqueId),
    );
    return {
      date,
      scheduled: isScheduledOn(circle.scheduleDays, date),
      session,
      students: withStatuses(onSheet, statusOf),
    };
  }
}
