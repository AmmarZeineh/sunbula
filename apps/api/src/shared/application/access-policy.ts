import { Inject, Injectable } from '@nestjs/common';
import { DomainError } from '../domain/domain-error';
import { mosqueDeactivated, mosqueNotFound } from '../domain/mosque-errors';
import { ACCESS_READ_PORT, type AccessReadPort } from './access-read.port';
import type { Actor } from './actor';

export interface RecordScope {
  studentId: string;
  mosqueId: string;
}

function notAllowed(): DomainError {
  return new DomainError('NOT_ALLOWED', 'You are not allowed to do this', 'forbidden');
}

/**
 * The single place that decides who may act on what. Deny by default: a rule that is
 * not backed by data yet refuses everyone, including platform admins.
 */
@Injectable()
export class AccessPolicy {
  constructor(@Inject(ACCESS_READ_PORT) private readonly read: AccessReadPort) {}

  async assertPlatformAdmin(actor: Actor): Promise<void> {
    if (!(await this.read.isPlatformAdmin(actor.accountId))) throw notAllowed();
  }

  /**
   * The actor is the mosque's current manager. Passes for a deactivated mosque too, so its
   * manager can still read; writes must also call assertMosqueWritable.
   */
  async assertManagerOf(actor: Actor, mosqueId: string): Promise<void> {
    const managerAccountId = await this.read.managerOf(mosqueId);
    if (managerAccountId === null) throw mosqueNotFound();
    if (managerAccountId !== actor.accountId) throw notAllowed();
  }

  /** Every write scoped to a mosque calls this: 409 MOSQUE_DEACTIVATED while deactivated. */
  async assertMosqueWritable(mosqueId: string): Promise<void> {
    const status = await this.read.mosqueStatus(mosqueId);
    if (status === null) throw mosqueNotFound();
    if (status === 'DEACTIVATED') throw mosqueDeactivated();
  }

  /** Filled in by Task 10 (circles): teacher of the circle OR manager of its mosque. */
  async assertCanTeach(_actor: Actor, _circleId: string): Promise<void> {
    throw notAllowed();
  }

  /** Filled in by Task 11 (students) and Task 12 (guardians). */
  async assertCanViewStudent(_actor: Actor, _studentId: string): Promise<void> {
    throw notAllowed();
  }

  /** Filled in by Task 11 and Task 12: whether the actor may see a record of that student in that mosque. */
  async canViewRecord(_actor: Actor, _record: RecordScope): Promise<boolean> {
    return false;
  }
}
