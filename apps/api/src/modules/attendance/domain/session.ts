import type { Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';
import { LocalDate } from '../../../shared/domain/local-date';
import { assertSessionDateNotInFuture } from '../../../shared/domain/record-time';
import { invalidDateRange, sessionDateOutOfRange } from './errors';

/** How many days back a session may still be opened (today itself is always allowed). */
export const SESSION_BACKDATE_DAYS = 7;

/** The most days (both ends included) one list of a circle's sessions may span. */
export const SESSION_LIST_MAX_DAYS = 31;

export type SessionKind = 'SCHEDULED' | 'EXTRA';

export interface SessionProps {
  id: string;
  circleId: string;
  /** The circle's mosque. */
  mosqueId: string;
  /** Local calendar date (Asia/Damascus), YYYY-MM-DD. */
  date: string;
  kind: SessionKind;
  /** The teacher or manager who opened it. */
  openedBy: string;
  openedAt: Date;
}

/** What opening a session needs to know about its circle. */
export interface SessionCircle {
  id: string;
  mosqueId: string;
  /** Weekdays the circle meets, 0 = Sunday .. 6 = Saturday. */
  scheduleDays: readonly number[];
}

export interface SessionOpening {
  circle: SessionCircle;
  date: LocalDate;
  openedBy: string;
}

export function isScheduledOn(scheduleDays: readonly number[], date: LocalDate): boolean {
  return scheduleDays.includes(date.weekday());
}

/** 400 SESSION_DATE_OUT_OF_RANGE unless `date` is today or one of the 7 days before (Damascus). */
export function assertSessionDateAllowed(date: LocalDate, clock: Clock): void {
  const today = LocalDate.today(clock);
  if (date.isAfter(today) || date.isBefore(today.addDays(-SESSION_BACKDATE_DAYS))) {
    throw sessionDateOutOfRange();
  }
}

/** 400 INVALID_DATE_RANGE unless `from` is on or before `to` and they span at most 31 days. */
export function assertSessionListRange(from: LocalDate, to: LocalDate): void {
  if (to.isBefore(from) || to.isAfter(from.addDays(SESSION_LIST_MAX_DAYS - 1))) {
    throw invalidDateRange(SESSION_LIST_MAX_DAYS);
  }
}

/** One meeting of a circle on a local date; at most one per circle and date. Never deleted. */
export class Session {
  private constructor(private readonly props: SessionProps) {}

  /** POST /circles/:id/sessions: today and the 7 days before only. */
  static open(input: SessionOpening, clock: Clock): Session {
    assertSessionDateAllowed(input.date, clock);
    return Session.create(input, clock);
  }

  /**
   * For records made in class and sent later, possibly days later from an offline phone: any
   * date up to today (400 SESSION_DATE_IN_FUTURE after it).
   */
  static openForRecords(input: SessionOpening, clock: Clock): Session {
    assertSessionDateNotInFuture(input.date, clock);
    return Session.create(input, clock);
  }

  private static create(input: SessionOpening, clock: Clock): Session {
    return new Session({
      id: newId(),
      circleId: input.circle.id,
      mosqueId: input.circle.mosqueId,
      date: input.date.iso,
      kind: isScheduledOn(input.circle.scheduleDays, input.date) ? 'SCHEDULED' : 'EXTRA',
      openedBy: input.openedBy,
      openedAt: clock.now(),
    });
  }

  static restore(props: SessionProps): Session {
    return new Session({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get circleId(): string {
    return this.props.circleId;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get date(): LocalDate {
    return LocalDate.parse(this.props.date);
  }
  get kind(): SessionKind {
    return this.props.kind;
  }

  toProps(): SessionProps {
    return { ...this.props };
  }
}
