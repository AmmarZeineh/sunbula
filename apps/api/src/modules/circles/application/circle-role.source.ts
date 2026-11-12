import { Inject, Injectable } from '@nestjs/common';
import type { Role, RoleSource } from '../../../shared/application/role-source';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';

/** Contributes a TEACHER role for each active circle (in an active mosque) the account teaches. */
@Injectable()
export class CircleRoleSource implements RoleSource {
  constructor(@Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository) {}

  async listRoles(accountId: string): Promise<Role[]> {
    const taught = await this.circles.listActiveTaughtBy(accountId);
    return taught.map((c) => ({
      role: 'TEACHER',
      circleId: c.circleId,
      circleName: c.circleName,
      mosqueId: c.mosqueId,
      mosqueName: c.mosqueName,
      scheduleDays: c.scheduleDays,
    }));
  }
}
