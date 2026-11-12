import type { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { studentNotFound } from '../../../shared/domain/student-errors';
import type { Student } from '../domain/student';
import type { StudentRepository } from './student.repository.port';

/**
 * Locks the student row for the rest of the transaction (see findByIdForUpdate); 404
 * STUDENT_NOT_FOUND. Lock order: Circle → Session → Student → Account, so a circle the write
 * needs is locked before calling this, and accounts after.
 */
export async function lockStudent(
  students: StudentRepository,
  studentId: string,
): Promise<Student> {
  const student = await students.findByIdForUpdate(studentId);
  if (!student) throw studentNotFound();
  return student;
}

/**
 * Both loaders lock the student row first, so they must run inside a transaction.
 *
 * For writes the circle's teacher may make (rename, guardians, guardian invites): 404
 * STUDENT_NOT_FOUND, then assertCanTeach on the student's current circle (its teacher or the
 * mosque's manager; 409 CIRCLE_ARCHIVED), then 409 MOSQUE_DEACTIVATED. A deactivated student
 * has no circle, so only the manager of its last mosque passes.
 */
export async function loadStudentForTeachingWrite(
  access: AccessPolicy,
  students: StudentRepository,
  actor: Actor,
  studentId: string,
): Promise<Student> {
  const student = await lockStudent(students, studentId);
  if (student.currentCircleId !== null) {
    await access.assertCanTeach(actor, student.currentCircleId);
  } else {
    await access.assertManagerOf(actor, student.currentMosqueId);
  }
  await access.assertMosqueWritable(student.currentMosqueId);
  return student;
}

/**
 * For manager-only writes (move, deactivate): 404 STUDENT_NOT_FOUND, then the manager rule
 * on the student's current mosque, then 409 MOSQUE_DEACTIVATED.
 */
export async function loadStudentForManagerWrite(
  access: AccessPolicy,
  students: StudentRepository,
  actor: Actor,
  studentId: string,
): Promise<Student> {
  const student = await lockStudent(students, studentId);
  await access.assertManagerOf(actor, student.currentMosqueId);
  await access.assertMosqueWritable(student.currentMosqueId);
  return student;
}
