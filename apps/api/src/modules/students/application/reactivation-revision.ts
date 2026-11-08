import type { Clock } from '../../../shared/domain/clock';
import {
  recordRevision,
  type Revision,
  type RevisionSnapshot,
} from '../../../shared/domain/revision';
import type { Student } from '../domain/student';

/** What a reactivation changes on the student: kept before and after in its Revision row. */
export function placementOf(student: Student): RevisionSnapshot {
  return { status: student.status, currentCircleId: student.currentCircleId };
}

/**
 * The STUDENT Revision of a deactivated student placed in a circle again, by
 * POST /students/:id/reactivate or by the redeem of a transfer code.
 */
export function reactivationRevision(
  student: Student,
  before: RevisionSnapshot,
  editedBy: string,
  clock: Clock,
): Revision {
  return recordRevision(
    { entityType: 'STUDENT', entityId: student.id, editedBy, before, after: placementOf(student) },
    clock,
  );
}
