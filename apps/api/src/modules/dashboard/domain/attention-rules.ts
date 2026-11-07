import { LocalDate } from '../../../shared/domain/local-date';

/** A student needs attention after this many local days without a recitation. */
export const RECITATION_GAP_DAYS = 14;
/** A student needs attention with at least this many ABSENT records in the absence window. */
export const ABSENCE_THRESHOLD = 3;
/** The absence window: the last 30 local days, today included. */
export const ABSENCE_WINDOW_DAYS = 30;
/** Scheduled days are checked this many local days back, today excluded. */
export const MISSED_SESSION_LOOKBACK_DAYS = 7;

export interface RecitationActivity {
  lastRecitationAt: Date | null;
  enrollmentStartedAt: Date | null;
}

/**
 * True when RECITATION_GAP_DAYS or more local days have passed since the later of the last
 * recitation and the enrollment start, so a newly enrolled student is not flagged at once.
 */
export function isWithoutRecitation(activity: RecitationActivity, today: LocalDate): boolean {
  const instants = [activity.lastRecitationAt, activity.enrollmentStartedAt].filter(
    (instant): instant is Date => instant !== null,
  );
  if (instants.length === 0) return true;
  const latest = new Date(Math.max(...instants.map((instant) => instant.getTime())));
  return !LocalDate.ofInstant(latest).isAfter(today.addDays(-RECITATION_GAP_DAYS));
}

/** The local dates (inclusive) whose sessions count toward frequent absences. */
export function absenceWindow(today: LocalDate): { from: LocalDate; to: LocalDate } {
  return { from: today.addDays(-(ABSENCE_WINDOW_DAYS - 1)), to: today };
}

export function isFrequentlyAbsent(absences: number): boolean {
  return absences >= ABSENCE_THRESHOLD;
}

/** The local dates (inclusive) checked for missed sessions: the lookback days before today. */
export function missedSessionWindow(today: LocalDate): { from: LocalDate; to: LocalDate } {
  return { from: today.addDays(-MISSED_SESSION_LOOKBACK_DAYS), to: today.addDays(-1) };
}

export interface ScheduledCircle {
  /** Weekdays the circle meets, 0 = Sunday. */
  scheduleDays: readonly number[];
  createdAt: Date;
}

/**
 * The scheduled weekdays in the lookback window (today excluded) after the local day the
 * circle was created that have no session, newest first.
 */
export function missedSessionDates(
  circle: ScheduledCircle,
  sessionDates: ReadonlySet<string>,
  today: LocalDate,
): LocalDate[] {
  const created = LocalDate.ofInstant(circle.createdAt);
  const missed: LocalDate[] = [];
  for (let back = 1; back <= MISSED_SESSION_LOOKBACK_DAYS; back++) {
    const date = today.addDays(-back);
    if (
      circle.scheduleDays.includes(date.weekday()) &&
      created.isBefore(date) &&
      !sessionDates.has(date.iso)
    ) {
      missed.push(date);
    }
  }
  return missed;
}
