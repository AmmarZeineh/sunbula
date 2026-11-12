import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import type { Student } from '../domain/student';
import { loadStudentForManagerWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * The manager moves an active student to another active circle of the same mosque
 * (400 CIRCLE_NOT_IN_MOSQUE otherwise; other mosques go through a transfer).
 */
@Injectable()
export class MoveStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, circleId: string): Promise<Student> {
    // Lock order Circle → Student. The target is locked so an archive of it running at the same
    // time cannot miss this student; an unknown one is answered after the student's checks.
    const target = await this.circles.findByIdForUpdate(circleId);
    const student = await loadStudentForManagerWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    if (!target) throw circleNotFound();
    student.moveTo(target, this.clock);
    await this.students.save(student);
    return student;
  }
}
