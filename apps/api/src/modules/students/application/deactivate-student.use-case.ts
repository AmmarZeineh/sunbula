import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import type { Student } from '../domain/student';
import { loadStudentForManagerWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * The manager deactivates a student: the open enrollment ends and the student leaves its
 * circle but stays listed in the mosque. Nothing is deleted. Idempotent.
 */
@Injectable()
export class DeactivateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string): Promise<Student> {
    const student = await loadStudentForManagerWrite(this.access, this.students, actor, studentId);
    student.deactivate(this.clock);
    await this.students.save(student);
    return student;
  }
}
