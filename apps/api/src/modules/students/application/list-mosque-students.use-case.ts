import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Student } from '../domain/student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** The mosque's manager; deactivated students of the mosque are included. A read. */
@Injectable()
export class ListMosqueStudentsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
  ) {}

  async execute(actor: Actor, mosqueId: string): Promise<Student[]> {
    await this.access.assertManagerOf(actor, mosqueId);
    return this.students.listByMosque(mosqueId);
  }
}
