import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { AccountProfiles } from '../../identity';
import type { TaughtCircle } from './circle-with-invite';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';

/** A read: allowed while the mosque is deactivated. */
@Injectable()
export class ListCirclesUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    private readonly profiles: AccountProfiles,
  ) {}

  async execute(actor: Actor, mosqueId: string, includeArchived: boolean): Promise<TaughtCircle[]> {
    await this.access.assertManagerOf(actor, mosqueId);
    const circles = await this.circles.listByMosque(mosqueId, { includeArchived });
    const withTeachers = await this.profiles.attach(circles, (c) => c.teacherAccountId);
    return withTeachers.map(([circle, teacher]) => ({ circle, teacher }));
  }
}
