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
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import type { StudentDetail } from './get-student.use-case';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { loadStudentForManagerWrite } from './load-student';
import { placementOf, reactivationRevision } from './reactivation-revision';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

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
    // Lock order Circle → Student. The circle is locked so an archive of it running at the same
    // time cannot miss this student; an unknown one is answered after the student's checks.
    const circle = await this.circles.findByIdForUpdate(circleId);
    const student = await loadStudentForManagerWrite(this.access, this.students, actor, studentId);
    student.assertInactive();
    if (!circle) throw circleNotFound();

    const before = placementOf(student);
    student.reactivateInto(circle, this.clock);
    await this.students.save(student);
    await this.revisions.add(reactivationRevision(student, before, actor.accountId, this.clock));
    return { student, guardians: await this.guardianships.listActiveWithAccounts(student.id) };
  }
}
