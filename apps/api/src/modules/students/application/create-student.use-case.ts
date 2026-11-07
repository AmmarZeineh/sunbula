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
import { AccountByPhoneResolver } from '../../identity';
import { type GuardianInput, Guardianship, parseGuardians } from '../domain/guardianship';
import { Student } from '../domain/student';
import { type GuardianInvite, inviteOutcome } from './guardian-invite';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

export interface CreateStudentCommand {
  fullName: string;
  guardians: readonly GuardianInput[];
}

export interface CreatedStudent {
  student: Student;
  invites: GuardianInvite[];
}

/**
 * The circle's teacher (or the mosque's manager) adds a student with their guardians' numbers
 * and names (a name is kept only for an account that has none, see AccountByPhoneResolver).
 */
@Injectable()
export class CreateStudentUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly accounts: AccountByPhoneResolver,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    circleId: string,
    command: CreateStudentCommand,
  ): Promise<CreatedStudent> {
    await this.access.assertCanTeach(actor, circleId);
    // Locked so an archive running at the same time waits (or is seen archived after it commits).
    const circle = await this.circles.findByIdForUpdate(circleId);
    if (!circle) throw circleNotFound();
    await this.access.assertMosqueWritable(circle.mosqueId);

    const student = Student.create({ fullName: command.fullName, circle }, this.clock);
    const guardians = parseGuardians(command.guardians);
    await this.students.save(student);

    const invites: GuardianInvite[] = [];
    const mayIssueInvite = (accountId: string) =>
      this.access.mayInviteNewRoleHolder(actor, accountId, circle.mosqueId);
    for (const person of guardians) {
      const guardian = await this.accounts.resolve(person, actor.accountId, { mayIssueInvite });
      await this.guardianships.save(
        Guardianship.add(
          { studentId: student.id, accountId: guardian.accountId, addedBy: actor.accountId },
          this.clock,
        ),
      );
      invites.push({ phone: person.phone.e164, ...inviteOutcome(guardian) });
    }
    return { student, invites };
  }
}
