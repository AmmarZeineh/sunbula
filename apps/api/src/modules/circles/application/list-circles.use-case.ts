import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import type { Circle } from '../domain/circle';
import { CIRCLE_REPOSITORY, type CircleRepository } from './circle.repository.port';

/** A read: allowed while the mosque is deactivated. */
@Injectable()
export class ListCirclesUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
  ) {}

  async execute(actor: Actor, mosqueId: string, includeArchived: boolean): Promise<Circle[]> {
    await this.access.assertManagerOf(actor, mosqueId);
    return this.circles.listByMosque(mosqueId, { includeArchived });
  }
}
