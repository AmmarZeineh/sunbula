import { createHash } from 'node:crypto';
import type { Grade } from '../../../shared/domain/labels.ar';
import type { AyahRange } from '../../quran';
import type { Mistake } from './mistake';

/** A submission as validated: note trimmed (blank → null), mistakes in mushaf order. */
export interface NormalizedSubmission {
  studentId: string;
  sessionId: string | null;
  range: AyahRange;
  grade: Grade;
  note: string | null;
  mistakes: readonly Mistake[];
}

/** Bumped if the canonical form ever changes, so old and new hashes never collide. */
const FORMAT = 'recitation-submission-v1';

/**
 * SHA-256 (hex) of the submission's canonical JSON: what an idempotent retry is compared with.
 * Computed once, from the request that created the recitation; corrections never change it.
 */
export function submissionFingerprint(submission: NormalizedSubmission): string {
  const canonical = JSON.stringify([
    FORMAT,
    submission.studentId,
    submission.sessionId,
    [submission.range.from.surah, submission.range.from.ayah],
    [submission.range.to.surah, submission.range.to.ayah],
    submission.grade,
    submission.note,
    submission.mistakes.map((m) => [m.surah, m.ayah, m.word, m.type]),
  ]);
  return createHash('sha256').update(canonical, 'utf8').digest('hex');
}
