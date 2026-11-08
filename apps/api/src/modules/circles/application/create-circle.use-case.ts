import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AccountByPhoneResolver, AccountProfiles } from '../../identity';
import { Circle } from '../domain/circle';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { type CircleWithInvite, withTeacherInvite } from './circle-with-invite';
import {
  TEACHER_ASSIGNMENT_REPOSITORY,
  type TeacherAssignmentRepository,
} from './teacher-assignment.repository.port';
import { recordTeacherHandover } from './teacher-handover';

export interface CreateCircleCommand {
  name: string;
  teacherPhone: string;
  teacherName: string;
  scheduleDays: readonly number[];
}

/**
 * The mosque's manager adds a circle with its teacher's phone number (may be their own). The
 * teacher's first assignment starts the circle's teacher history in the same transaction.
 */
@Injectable()
export class CreateCircleUseCase {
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
    mosqueId: string,
    command: CreateCircleCommand,
  ): Promise<CircleWithInvite> {
    await this.access.assertManagerOf(actor, mosqueId);
    await this.access.assertMosqueWritable(mosqueId);
    const phone = PhoneNumber.parse(command.teacherPhone);
    const teacher = await this.accounts.resolve(
      { phone, name: command.teacherName },
      actor.accountId,
      {
        mayIssueInvite: (accountId) =>
          this.access.mayInviteNewRoleHolder(actor, accountId, mosqueId),
      },
    );
    const circle = Circle.create(
      {
        mosqueId,
        name: command.name,
        teacherAccountId: teacher.accountId,
        scheduleDays: command.scheduleDays,
      },
      this.clock,
    );
    await this.circles.save(circle);
    await recordTeacherHandover(this.assignments, circle.id, circle.teacherAccountId, this.clock);
    const profile = await this.profiles.byId(circle.teacherAccountId);
    return withTeacherInvite({ circle, teacher: profile }, teacher);
  }
}
