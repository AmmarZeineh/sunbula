import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  REVISION_REPOSITORY,
  type RevisionRepository,
} from '../../../shared/application/revision.repository.port';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { recordRevision, type RevisionSnapshot } from '../../../shared/domain/revision';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import type { Student } from '../domain/student';
import type { StudentDetail } from './get-student.use-case';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForManagerWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/** What a reactivation changes on the student, kept in its Revision row. */
function placementOf(student: Student): RevisionSnapshot {
  return { status: student.status, currentCircleId: student.currentCircleId };
}

/**
 * The manager of a deactivated student's last mosque places it in one of that mosque's active
 * circles again: a new enrollment opens, the student is ACTIVE, and a STUDENT Revision row keeps
 * who did it. Guardians stay. Another mosque takes the student through a transfer instead.
 *
 * Errors, in order: 404 STUDENT_NOT_FOUND, 403 NOT_ALLOWED, 409 MOSQUE_DEACTIVATED, 409
 * STUDENT_ALREADY_ACTIVE, 404 CIRCLE_NOT_FOUND, 400 CIRCLE_NOT_IN_MOSQUE, 409 CIRCLE_ARCHIVED.
 */
@Injectable()
export class ReactivateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(REVISION_REPOSITORY) private readonly revisions: RevisionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, circleId: string): Promise<StudentDetail> {
    const student = await loadStudentForManagerWrite(this.access, this.students, actor, studentId);
    student.assertInactive();
    // Locked so an archive of the circle running at the same time cannot miss this student.
    const circle = await this.circles.findByIdForUpdate(circleId);
    if (!circle) throw circleNotFound();

    const before = placementOf(student);
    student.reactivateInto(circle, this.clock);
    await this.students.save(student);
    await this.revisions.add(
      recordRevision(
        {
          entityType: 'STUDENT',
          entityId: student.id,
          editedBy: actor.accountId,
          before,
          after: placementOf(student),
        },
        this.clock,
      ),
    );
    return { student, guardians: await this.guardianships.listActiveWithAccounts(student.id) };
  }
}
