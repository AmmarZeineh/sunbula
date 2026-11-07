import { DomainError } from '../../../shared/domain/domain-error';
import { LocalDate } from '../../../shared/domain/local-date';

const ISO_MONTH = /^\d{4}-(0[1-9]|1[0-2])$/;

/** A calendar month in Asia/Damascus: its days as dates and as a half-open range of instants. */
export class LocalMonth {
  readonly firstDay: LocalDate;
  /** The first day of the following month (exclusive end). */
  readonly nextFirstDay: LocalDate;

  private constructor(readonly iso: string) {
    this.firstDay = LocalDate.parse(`${iso}-01`);
    this.nextFirstDay = this.firstDay.addDays(31).startOfMonth();
  }

  static parse(iso: string): LocalMonth {
    if (!ISO_MONTH.test(iso)) {
      throw new DomainError('INVALID_DATE', 'Invalid month', 'validation');
    }
    return new LocalMonth(iso);
  }

  static of(date: LocalDate): LocalMonth {
    return new LocalMonth(date.iso.slice(0, 7));
  }

  /** Local 00:00 of the first day (inclusive). */
  get startInstant(): Date {
    return this.firstDay.startInstant();
  }

  /** Local 00:00 of the first day of the next month (exclusive). */
  get endInstant(): Date {
    return this.nextFirstDay.startInstant();
  }
}
