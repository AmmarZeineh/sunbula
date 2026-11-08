import type { Clock } from './clock';
import { DomainError } from './domain-error';

const TIME_ZONE = 'Asia/Damascus';
const ISO_DATE = /^(\d{4})-(\d{2})-(\d{2})$/;
const DAY_MS = 86_400_000;

const formatter = new Intl.DateTimeFormat('en-CA', {
  timeZone: TIME_ZONE,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
});

const wallClock = new Intl.DateTimeFormat('en-CA', {
  timeZone: TIME_ZONE,
  hourCycle: 'h23',
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
  hour: '2-digit',
  minute: '2-digit',
  second: '2-digit',
});

/** How far Damascus wall-clock time is ahead of UTC at the instant, in milliseconds. */
function offsetAt(epochMs: number): number {
  const parts: Record<string, number> = {};
  for (const part of wallClock.formatToParts(new Date(epochMs))) {
    if (part.type !== 'literal') parts[part.type] = Number(part.value);
  }
  const wall = Date.UTC(
    parts['year'] ?? 0,
    (parts['month'] ?? 1) - 1,
    parts['day'] ?? 1,
    parts['hour'] ?? 0,
    parts['minute'] ?? 0,
    parts['second'] ?? 0,
  );
  return wall - Math.floor(epochMs / 1000) * 1000;
}

/** A calendar date in the Asia/Damascus time zone. */
export class LocalDate {
  private constructor(readonly iso: string) {}

  static today(clock: Clock): LocalDate {
    return LocalDate.ofInstant(clock.now());
  }

  /** The Damascus calendar date the instant falls on. */
  static ofInstant(instant: Date): LocalDate {
    return new LocalDate(formatter.format(instant));
  }

  static parse(iso: string): LocalDate {
    const match = ISO_DATE.exec(iso);
    if (match) {
      const utc = new Date(`${iso}T00:00:00Z`);
      if (!Number.isNaN(utc.getTime()) && utc.toISOString().startsWith(iso)) {
        return new LocalDate(iso);
      }
    }
    throw new DomainError('INVALID_DATE', 'Invalid date', 'validation');
  }

  weekday(): 0 | 1 | 2 | 3 | 4 | 5 | 6 {
    return this.utc().getUTCDay() as 0 | 1 | 2 | 3 | 4 | 5 | 6;
  }

  addDays(n: number): LocalDate {
    return new LocalDate(new Date(this.utc().getTime() + n * DAY_MS).toISOString().slice(0, 10));
  }

  startOfMonth(): LocalDate {
    return new LocalDate(`${this.iso.slice(0, 8)}01`);
  }

  isAfter(other: LocalDate): boolean {
    return this.iso > other.iso;
  }

  isBefore(other: LocalDate): boolean {
    return this.iso < other.iso;
  }

  /** The instant this date begins in Damascus (local 00:00). */
  startInstant(): Date {
    const midnightAsUtc = this.utc().getTime();
    // Two passes settle the offset when it differs on either side of a DST change.
    const guess = midnightAsUtc - offsetAt(midnightAsUtc);
    return new Date(midnightAsUtc - offsetAt(guess));
  }

  private utc(): Date {
    return new Date(`${this.iso}T00:00:00Z`);
  }
}
