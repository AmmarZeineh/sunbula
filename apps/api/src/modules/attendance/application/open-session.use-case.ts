import { Inject, Injectable } from '@nestjs/common';
import { Transactional } from '@nestjs-cls/transactional';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { LocalDate } from '../../../shared/domain/local-date';
import {
  CIRCLE_REPOSITORY,
  type CircleRepository,
} from '../../circles/application/circle.repository.port';
import { Session, assertSessionDateAllowed } from '../domain/session';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

/**
 * The circle's teacher or its mosque's manager opens the session of a local date (default
 * today, Asia/Damascus; today and the 7 days before only). Idempotent per circle and date:
 * runs under the circle's row lock, so a retry or a concurrent request gets the same session.
 */
@Injectable()
export class OpenSessionUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(CIRCLE_REPOSITORY) private readonly circles: CircleRepository,
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Transactional()
  async execute(actor: Actor, circleId: string, rawDate?: string): Promise<Session> {
    // Lock first, so the checks below see the state the previous writer committed.
    const circle = await this.circles.findByIdForUpdate(circleId);
    if (!circle) throw circleNotFound();
    await this.access.assertCanTeach(actor, circle.id);
    await this.access.assertMosqueWritable(circle.mosqueId);
    const date = rawDate === undefined ? LocalDate.today(this.clock) : LocalDate.parse(rawDate);
    assertSessionDateAllowed(date, this.clock);
    const existing = await this.sessions.findByCircleAndDate(circle.id, date.iso);
    if (existing) return existing;
    const session = Session.open({ circle, date, openedBy: actor.accountId }, this.clock);
    await this.sessions.save(session);
    return session;
  }
}
