import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { studentNotFound } from '../../../shared/domain/student-errors';
import type { Student } from '../domain/student';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianView,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** The full record of a student with its active guardians. */
export interface StudentDetail {
  student: Student;
  guardians: GuardianView[];
}

/**
 * `current`: the full record with its active guardians. `history`: a former mosque's manager
 * sees only who the student is, not where they are now nor their families' numbers.
 */
export type StudentView =
  ({ scope: 'current' } & StudentDetail) | { scope: 'history'; student: Student };

/** Anyone AccessPolicy.studentViewScope lets through, with the view it grants. */
@Injectable()
export class GetStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
  ) {}

  async execute(actor: Actor, studentId: string): Promise<StudentView> {
    const scope = await this.access.studentViewScope(actor, studentId);
    const student = await this.students.findById(studentId);
    if (!student) throw studentNotFound();
    if (scope === 'history') return { scope, student };
    return {
      scope,
      student,
      guardians: await this.guardianships.listActiveWithAccounts(studentId),
    };
  }
}
