import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Student } from '../domain/student';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** The circle's teacher or the mosque's manager corrects an active student's name. */
@Injectable()
export class RenameStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, fullName: string): Promise<Student> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.rename(fullName);
    await this.students.save(student);
    return student;
  }
}
