import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AccountByPhoneResolver, AccountProfiles } from '../../identity';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { type CircleWithInvite, withTeacherInvite } from './circle-with-invite';
import { loadCircleForManagerWrite } from './load-managed-circle';
import {
  TEACHER_ASSIGNMENT_REPOSITORY,
  type TeacherAssignmentRepository,
} from './teacher-assignment.repository.port';
import { recordTeacherHandover } from './teacher-handover';

export interface AssignTeacherCommand {
  teacherPhone: string;
  teacherName: string;
}

/**
 * Moves the TEACHER role to another phone number; the old teacher's account stays. The handover
 * is kept in the circle's teacher history (same transaction, under the circle's row lock), so
 * the old teacher's offline records of their classes are still accepted later.
 */
@Injectable()
export class AssignTeacherUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly accounts: AccountByPhoneResolver,
    private readonly profiles: AccountProfiles,
    @Inject(TEACHER_ASSIGNMENT_REPOSITORY)
    private readonly assignments: TeacherAssignmentRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(
    actor: Actor,
    circleId: string,
    command: AssignTeacherCommand,
  ): Promise<CircleWithInvite> {
    const phone = PhoneNumber.parse(command.teacherPhone);
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    circle.assertActive();
    const teacher = await this.accounts.resolve(
      { phone, name: command.teacherName },
      actor.accountId,
      {
        mayIssueInvite: (accountId) =>
          this.access.mayInviteNewRoleHolder(actor, accountId, circle.mosqueId),
      },
    );
    circle.assignTeacher(teacher.accountId);
    await this.circles.save(circle);
    await recordTeacherHandover(this.assignments, circle.id, circle.teacherAccountId, this.clock);
    const profile = await this.profiles.byId(circle.teacherAccountId);
    return withTeacherInvite({ circle, teacher: profile }, teacher);
  }
}
