import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { LocalDate } from '../../../shared/domain/local-date';
import { type Session, assertSessionListRange } from '../domain/session';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

/**
 * The circle's sessions dated in a range of local dates (both ends included, at most 31 days:
 * 400 INVALID_DATE_RANGE), oldest first. Teacher or manager under assertCanReadCircle (the
 * manager also of an archived circle); a read, so allowed in a deactivated mosque.
 */
@Injectable()
export class ListCircleSessionsUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
  ) {}

  async execute(
    actor: Actor,
    circleId: string,
    rawFrom: string,
    rawTo: string,
  ): Promise<Session[]> {
    await this.access.assertCanReadCircle(actor, circleId);
    const from = LocalDate.parse(rawFrom);
    const to = LocalDate.parse(rawTo);
    assertSessionListRange(from, to);
    return this.sessions.listByCircleBetween(circleId, from.iso, to.iso);
  }
}
