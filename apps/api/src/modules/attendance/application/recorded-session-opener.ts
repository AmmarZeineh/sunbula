import { Inject, Injectable } from '@nestjs/common';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import type { LocalDate } from '../../../shared/domain/local-date';
import { Session, type SessionCircle } from '../domain/session';
import { SESSION_REPOSITORY, type SessionRepository } from './session.repository.port';

/**
 * Finds or opens the session that records made in class belong to, however late they are sent
 * (offline attendance and recitations address a session by circle and date, never by id). The
 * caller has locked the circle's row and authorized the write, so two phones syncing one class
 * get one session.
 */
@Injectable()
export class RecordedSessionOpener {
  constructor(
    @Inject(SESSION_REPOSITORY) private readonly sessions: SessionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  /**
   * The circle's session on the date with its row locked (Circle → Session lock order): the
   * existing one, or a new one opened by `openedBy`, SCHEDULED on one of the circle's days and
   * EXTRA otherwise. Any date up to today (400 SESSION_DATE_IN_FUTURE after it).
   */
  async findOrOpen(circle: SessionCircle, date: LocalDate, openedBy: string): Promise<Session> {
    return (await this.findLocked(circle, date)) ?? this.open(circle, date, openedBy);
  }

  /** The circle's existing session on the date, row-locked; null if none was opened. */
  async findLocked(circle: SessionCircle, date: LocalDate): Promise<Session | null> {
    const existing = await this.sessions.findByCircleAndDate(circle.id, date.iso);
    if (!existing) return null;
    const locked = await this.sessions.findByIdForUpdate(existing.id);
    if (!locked) throw new Error(`Session ${existing.id} vanished`);
    return locked;
  }

  /** Opens the date's session; the caller found none under the circle's lock. */
  async open(circle: SessionCircle, date: LocalDate, openedBy: string): Promise<Session> {
    // The insert holds the new row's lock until the transaction ends.
    const session = Session.openForRecords({ circle, date, openedBy }, this.clock);
    await this.sessions.save(session);
    return session;
  }
}
