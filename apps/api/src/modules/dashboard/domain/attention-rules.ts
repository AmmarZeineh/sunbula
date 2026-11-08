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
  /** When the student's current stay in the mosque began (see mosqueStayStartedAt). */
  stayStartedAt: Date | null;
}

/** One enrollment of a student, in any mosque. */
export interface StayEnrollment {
  mosqueId: string;
  startedAt: Date;
  endedAt: Date | null;
}

/**
 * When the student's current, uninterrupted stay in the mosque began: the start of the earliest
 * enrollment reached from the open one by stepping back through enrollments in the mosque that
 * each ended on the local day (or after) the next one started, i.e. moves between its circles.
 * A day without an enrollment there, or a stay in another mosque, starts a new stay. Null when
 * the open enrollment is missing or in another mosque.
 */
export function mosqueStayStartedAt(
  enrollments: readonly StayEnrollment[],
  mosqueId: string,
): Date | null {
  const newestFirst = [...enrollments].sort(
    (a, b) => b.startedAt.getTime() - a.startedAt.getTime(),
  );
  const [open, ...earlier] = newestFirst;
  if (!open || open.endedAt !== null || open.mosqueId !== mosqueId) return null;
  let start = open;
  for (const previous of earlier) {
    const continuous =
      previous.mosqueId === mosqueId &&
      previous.endedAt !== null &&
      !LocalDate.ofInstant(previous.endedAt).isBefore(LocalDate.ofInstant(start.startedAt));
    if (!continuous) break;
    start = previous;
  }
  return start.startedAt;
}

/**
 * True when RECITATION_GAP_DAYS or more local days have passed since the later of the last
 * recitation and the start of the student's stay in the mosque, so a student new to the mosque
 * is not flagged at once, while a move between its circles does not restart the count.
 */
export function isWithoutRecitation(activity: RecitationActivity, today: LocalDate): boolean {
  const instants = [activity.lastRecitationAt, activity.stayStartedAt].filter(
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
