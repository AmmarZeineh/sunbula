import { createHash } from 'node:crypto';
import type { StudentGender } from '../../../shared/domain/student-gender';

/** A create-student request as compared on retry: names trimmed, numbers in E.164. */
export interface StudentCreation {
  circleId: string;
  fullName: string;
  gender: StudentGender;
  /** Distinct numbers in request order, each with the first name given for it. */
  guardians: readonly { e164: string; name: string }[];
}

/** Bumped if the canonical form ever changes, so old and new hashes never collide. */
const FORMAT = 'student-creation-v2';

/**
 * SHA-256 (hex) of the request's canonical JSON: what a retry with the same idempotency key is
 * compared with, so a number typed in another format is still the same request.
 */
export function studentCreationFingerprint(creation: StudentCreation): string {
  const canonical = JSON.stringify([
    FORMAT,
    creation.circleId,
    creation.fullName.trim(),
    creation.gender,
    creation.guardians.map((g) => [g.e164, g.name.trim()]),
  ]);
  return createHash('sha256').update(canonical, 'utf8').digest('hex');
}
