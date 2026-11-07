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

export interface StudentDetail {
  student: Student;
  guardians: GuardianView[];
}

/** Anyone AccessPolicy.assertCanViewStudent lets through. */
@Injectable()
export class GetStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
  ) {}

  async execute(actor: Actor, studentId: string): Promise<StudentDetail> {
    await this.access.assertCanViewStudent(actor, studentId);
    const student = await this.students.findById(studentId);
    if (!student) throw studentNotFound();
    return { student, guardians: await this.guardianships.listActiveWithPhones(studentId) };
  }
}
