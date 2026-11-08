import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { AccountProfiles } from '../../identity';
import { circleHasStudents } from '../domain/circle';
import type { TaughtCircle } from './circle-with-invite';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { loadCircleForManagerWrite } from './load-managed-circle';

/**
 * No data is deleted: the circle's TEACHER role disappears and its changes are refused.
 * Idempotent. Refused (409 CIRCLE_HAS_STUDENTS) while active students are in the circle:
 * move or deactivate them first, so no student is left in an archived circle.
 */
@Injectable()
export class ArchiveCircleUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly profiles: AccountProfiles,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, circleId: string): Promise<TaughtCircle> {
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    if (circle.isActive && (await this.circles.hasActiveStudents(circle.id))) {
      throw circleHasStudents();
    }
    circle.archive(this.clock);
    await this.circles.save(circle);
    return { circle, teacher: await this.profiles.byId(circle.teacherAccountId) };
  }
}
