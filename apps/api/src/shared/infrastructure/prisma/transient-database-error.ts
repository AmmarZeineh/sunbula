import { Prisma } from '@prisma/client';

/**
 * Prisma codes of failures that a retry may not hit: P2024 (no connection from the pool in
 * time), P2028 (the transaction timed out, or could not start in time), P2034 (a write conflict
 * or deadlock).
 */
const TRANSIENT_CODES: ReadonlySet<string> = new Set(['P2024', 'P2028', 'P2034']);
/** Postgres SQLSTATE deadlock_detected. */
const DEADLOCK = '40P01';

/**
 * Whether the error is a database failure caused by load or lock contention rather than by the
 * request, so the client should simply try again. A raw query (SELECT ... FOR UPDATE) reports a
 * deadlock as P2010 with the SQLSTATE in `meta.code`.
 */
export function isTransientDatabaseError(error: unknown): boolean {
  if (error instanceof Prisma.PrismaClientKnownRequestError) {
    return TRANSIENT_CODES.has(error.code) || error.meta?.['code'] === DEADLOCK;
  }
  if (error instanceof Prisma.PrismaClientUnknownRequestError) {
    return error.message.includes(DEADLOCK);
  }
  return false;
}
