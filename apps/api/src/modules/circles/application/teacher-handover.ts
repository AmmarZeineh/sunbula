import type { Clock } from '../../../shared/domain/clock';
import { TeacherAssignment } from '../domain/teacher-assignment';
import type { TeacherAssignmentRepository } from './teacher-assignment.repository.port';

/**
 * Records that `accountId` teaches the circle from now on: ends the circle's open assignment,
 * if it is another account's, and opens one for `accountId`. Nothing changes when `accountId`
 * already holds the open one. Called in the transaction that changes Circle.teacherAccountId,
 * under the circle's row lock (or right after inserting a new circle).
 */
export async function recordTeacherHandover(
  assignments: TeacherAssignmentRepository,
  circleId: string,
  accountId: string,
  clock: Clock,
): Promise<void> {
  const open = await assignments.findOpen(circleId);
  if (open?.accountId === accountId) return;
  if (open) {
    open.end(clock);
    await assignments.save(open);
  }
  await assignments.save(TeacherAssignment.start({ circleId, accountId }, clock));
}
