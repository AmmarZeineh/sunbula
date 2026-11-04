export type DomainErrorKind =
  'validation' | 'not_found' | 'forbidden' | 'conflict' | 'unauthorized' | 'rate_limited';

export class DomainError extends Error {
  constructor(
    readonly code: string,
    message: string,
    readonly kind: DomainErrorKind,
  ) {
    super(message);
    this.name = 'DomainError';
  }
}
