import { ar } from '../i18n/ar';

/**
 * A failed API call. `code` is the API's error code, or one of the client's own: OFFLINE (no
 * answer), UNEXPECTED (an answer the schema rejects), SESSION_EXPIRED (refresh failed).
 */
export class ApiError extends Error {
  constructor(
    readonly code: string,
    readonly status: number,
    message?: string,
  ) {
    super(message ?? code);
    this.name = 'ApiError';
  }
}

const messages: Record<string, string> = ar.errors;

/** The Arabic message for any failure; codes without one get the generic message. */
export function errorMessage(error: unknown): string {
  if (error instanceof ApiError) return messages[error.code] ?? ar.errors.generic;
  return ar.errors.generic;
}
