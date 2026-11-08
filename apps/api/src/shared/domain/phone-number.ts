import { parsePhoneNumberFromString } from 'libphonenumber-js/max';
import { DomainError } from './domain-error';

export class PhoneNumber {
  private constructor(readonly e164: string) {}

  static parse(raw: string): PhoneNumber {
    const parsed = parsePhoneNumberFromString(raw.trim(), 'SY');
    if (!parsed?.isValid()) {
      throw new DomainError('INVALID_PHONE', 'Invalid phone number', 'validation');
    }
    return new PhoneNumber(parsed.number);
  }

  /** Digits only, as used in wa.me links. */
  toWhatsAppDigits(): string {
    return this.e164.slice(1);
  }
}
