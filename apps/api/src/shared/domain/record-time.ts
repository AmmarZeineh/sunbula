import type { Clock } from './clock';
import { DomainError } from './domain-error';
import { LocalDate } from './local-date';

/**
 * How far a client-supplied recordedAt may lie ahead of the server's clock: the slack for a
 * phone whose clock runs a little fast.
 */
export const RECORDED_AT_MAX_AHEAD_MS = 5 * 60_000;

/** A session date after today (Asia/Damascus). */
export function sessionDateInFuture(): DomainError {
  return new DomainError('SESSION_DATE_IN_FUTURE', 'The session date is after today', 'validation');
}

/** 400 SESSION_DATE_IN_FUTURE unless `date` is today or earlier (Asia/Damascus). */
export function assertSessionDateNotInFuture(date: LocalDate, clock: Clock): void {
  if (date.isAfter(LocalDate.today(clock))) throw sessionDateInFuture();
}

/**
 * Checks the time a client says a record was made (in class or in a later correction, possibly
 * offline, possibly days ago): 400 RECORDED_AT_IN_FUTURE when it is more than 5 minutes ahead
 * of the server's clock, then, when the record belongs to a session `date`, 400
 * RECORDED_AT_BEFORE_DATE when it is before that date began in Asia/Damascus. A later day is
 * fine: a correction may be made days after the class.
 */
export function assertRecordedAt(recordedAt: Date, clock: Clock, date?: LocalDate): void {
  if (recordedAt.getTime() > clock.now().getTime() + RECORDED_AT_MAX_AHEAD_MS) {
    throw new DomainError(
      'RECORDED_AT_IN_FUTURE',
      'recordedAt is in the future; check the device clock',
      'validation',
    );
  }
  if (date !== undefined && recordedAt.getTime() < date.startInstant().getTime()) {
    throw new DomainError(
      'RECORDED_AT_BEFORE_DATE',
      'recordedAt is before the session date (Asia/Damascus)',
      'validation',
    );
  }
}
