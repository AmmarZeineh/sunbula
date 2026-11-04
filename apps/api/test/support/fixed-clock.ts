import type { Clock } from '../../src/shared/domain/clock';

/** Test helper: a clock whose time is set explicitly. */
export class FixedClock implements Clock {
  constructor(private current: Date) {}

  now(): Date {
    return new Date(this.current.getTime());
  }

  set(date: Date): void {
    this.current = date;
  }
}
