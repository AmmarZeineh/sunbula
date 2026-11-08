import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import {
  ACCOUNT_REPOSITORY,
  type AccountRepository,
} from '../../identity/application/account.repository.port';
import { AccountByPhoneResolver } from '../../identity';
import { type GuardianInput, Guardianship, assertCanAddGuardian } from '../domain/guardianship';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';
import { type InviteOutcome, inviteOutcome } from './guardian-invite';
import { loadStudentForTeachingWrite } from './load-student';
import { STUDENT_REPOSITORY, type StudentRepository } from './student.repository.port';

/**
 * The circle's teacher or the mosque's manager adds a guardian number to an active student; the
 * name is kept only for an account that has none (see AccountByPhoneResolver). Adding a number
 * that is already an active guardian changes nothing (not even a missing name) and issues no
 * invite.
 */
@Injectable()
export class AddGuardianUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(STUDENT_REPOSITORY) private readonly students: StudentRepository,
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
    @Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository,
    private readonly resolver: AccountByPhoneResolver,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, studentId: string, input: GuardianInput): Promise<InviteOutcome> {
    const student = await loadStudentForTeachingWrite(this.access, this.students, actor, studentId);
    student.assertActive();
    const phone = PhoneNumber.parse(input.phone);

    const existing = await this.accounts.findByPhone(phone);
    if (existing && (await this.guardianships.findActive(student.id, existing.id))) return {};

    assertCanAddGuardian(await this.guardianships.countActive(student.id));
    const guardian = await this.resolver.resolve({ phone, name: input.name }, actor.accountId, {
      mayIssueInvite: (accountId) =>
        this.access.mayInviteNewRoleHolder(actor, accountId, student.currentMosqueId),
    });
    await this.guardianships.save(
      Guardianship.add(
        { studentId: student.id, accountId: guardian.accountId, addedBy: actor.accountId },
        this.clock,
      ),
    );
    return inviteOutcome(guardian);
  }
}
