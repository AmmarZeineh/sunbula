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
import { AccountByPhoneResolver, type IssuedInvite } from '../../identity';
import { Guardianship, parseGuardianPhones } from '../domain/guardianship';
import { Student } from '../domain/student';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

export interface CreateStudentCommand {
  fullName: string;
  guardianPhones: readonly string[];
}

export interface GuardianInvite {
  /** E.164. */
  phone: string;
  /** Only when the guardian account has no password yet. */
  invite?: IssuedInvite;
}

export interface CreatedStudent {
  student: Student;
  invites: GuardianInvite[];
}

/** The circle's teacher (or the mosque's manager) adds a student with their guardians' numbers. */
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
    const circle = await this.circles.findById(circleId);
    if (!circle) throw circleNotFound();
    await this.access.assertMosqueWritable(circle.mosqueId);

    const student = Student.create({ fullName: command.fullName, circle }, this.clock);
    const phones = parseGuardianPhones(command.guardianPhones);
    await this.students.save(student);

    const invites: GuardianInvite[] = [];
    for (const phone of phones) {
      const guardian = await this.accounts.resolve(phone, actor.accountId);
      await this.guardianships.save(
        Guardianship.add(
          { studentId: student.id, accountId: guardian.accountId, addedBy: actor.accountId },
          this.clock,
        ),
      );
      invites.push(
        guardian.invite ? { phone: phone.e164, invite: guardian.invite } : { phone: phone.e164 },
      );
    }
    return { student, invites };
  }
}
