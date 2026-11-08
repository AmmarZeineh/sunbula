import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Student } from '../domain/student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** The circle's teacher or the mosque's manager; a read, so allowed while the mosque is deactivated. */
@Injectable()
export class ListCircleStudentsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
  ) {}

  async execute(actor: Actor, circleId: string): Promise<Student[]> {
    await this.access.assertCanTeach(actor, circleId);
    return this.students.listByCircle(circleId);
  }
}
