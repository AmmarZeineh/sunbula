import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Circle } from '../domain/circle';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';
import { loadCircleForManagerWrite } from './load-managed-circle';

export interface UpdateCircleCommand {
  name?: string;
  scheduleDays?: readonly number[];
}

/** Renames and/or reschedules an active circle. */
@Injectable()
export class UpdateCircleUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
  ) {}

  @Transactional()
  async execute(actor: Actor, circleId: string, command: UpdateCircleCommand): Promise<Circle> {
    const circle = await loadCircleForManagerWrite(this.access, this.circles, actor, circleId);
    circle.assertActive();
    if (command.name !== undefined) circle.rename(command.name);
    if (command.scheduleDays !== undefined) circle.reschedule(command.scheduleDays);
    await this.circles.save(circle);
    return circle;
  }
}
