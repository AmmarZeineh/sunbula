import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { StudentGender } from '../../../shared/domain/student-gender';
import type { Student } from '../domain/student';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** The fields to change; the absent ones are kept. */
export interface StudentChanges {
  fullName?: string;
  gender?: StudentGender;
}

/** The circle's teacher or the mosque's manager corrects an active student's name or gender. */
@Injectable()
export class UpdateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, changes: StudentChanges): Promise<Student> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    if (changes.fullName !== undefined) student.rename(changes.fullName);
    if (changes.gender !== undefined) student.changeGender(changes.gender);
    await this.students.save(student);
    return student;
  }
}
