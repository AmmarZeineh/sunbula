import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Student } from '../domain/student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * The platform admin: the students whose current mosque is the mosque, deactivated ones
 * included, sorted by fullName (Arabic collation, then id). 404 MOSQUE_NOT_FOUND. A read.
 */
@Injectable()
export class AdminListMosqueStudentsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
  ) {}

  async execute(actor: Actor, mosqueId: string): Promise<Student[]> {
    await this.access.assertPlatformAdmin(actor);
    await this.access.isMosqueDeactivated(mosqueId); // 404 MOSQUE_NOT_FOUND
    const students = await this.students.listByMosque(mosqueId);
    return [...students].sort(
      (a, b) => a.fullName.localeCompare(b.fullName, 'ar') || a.id.localeCompare(b.id),
    );
  }
}
