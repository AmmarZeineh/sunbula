import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { LocalDate } from '../../../shared/domain/local-date';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
} from './attendance-record.repository.port';
import { ATTENDANCE_ROSTER, type AttendanceRoster } from './attendance-roster.port';
import { type SessionSheet, sessionSheetOn } from './session-sheet';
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
    const { sessions, records, roster } = this;
    return sessionSheetOn({ sessions, records, roster }, circle, LocalDate.parse(rawDate));
  }
}
