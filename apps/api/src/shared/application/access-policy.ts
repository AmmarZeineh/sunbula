import { Inject, Injectable } from '@nestjs/common';
import { circleArchived, circleNotFound } from '../domain/circle-errors';
import { DomainError } from '../domain/domain-error';
import { mosqueDeactivated, mosqueNotFound } from '../domain/mosque-errors';
import { studentNotFound } from '../domain/student-errors';
import { ACCESS_READ_PORT, type AccessReadPort, type StudentPlacement } from './access-read.port';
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

  /**
   * The actor is the circle's teacher or the manager of its mosque, and the circle is active
   * (409 CIRCLE_ARCHIVED otherwise; checked after authorization so outsiders learn nothing).
   * Writes must also call assertMosqueWritable for the circle's mosque.
   */
  async assertCanTeach(actor: Actor, circleId: string): Promise<void> {
    const circle = await this.read.circle(circleId);
    if (circle === null) throw circleNotFound();
    const isTeacher = circle.teacherAccountId === actor.accountId;
    if (!isTeacher && (await this.read.managerOf(circle.mosqueId)) !== actor.accountId) {
      throw notAllowed();
    }
    if (circle.status === 'ARCHIVED') throw circleArchived();
  }

  /**
   * The actor may see the student: an active guardian, the manager of the student's current
   * mosque, the teacher of their current circle, or the manager of any mosque in their
   * enrollment history (an old mosque still sees the student it taught). 404 STUDENT_NOT_FOUND
   * for an unknown id, 403 NOT_ALLOWED otherwise. Platform admins do not bypass this.
   */
  async assertCanViewStudent(actor: Actor, studentId: string): Promise<void> {
    const placement = await this.read.studentPlacement(studentId);
    if (placement === null) throw studentNotFound();
    if (await this.hasCurrentAccess(actor, studentId, placement)) return;
    for (const mosqueId of await this.read.enrollmentMosqueIds(studentId)) {
      if (await this.isManager(actor, mosqueId)) return;
    }
    throw notAllowed();
  }

  /**
   * Whether the actor may see one record (recitation, attendance, ...) of the student: an
   * active guardian, the current mosque's manager or current circle's teacher see all of the
   * student's records; any other mosque's manager only the records made in that mosque.
   */
  async canViewRecord(actor: Actor, record: RecordScope): Promise<boolean> {
    const placement = await this.read.studentPlacement(record.studentId);
    if (placement === null) return false;
    if (await this.hasCurrentAccess(actor, record.studentId, placement)) return true;
    return this.isManager(actor, record.mosqueId);
  }

  private async hasCurrentAccess(
    actor: Actor,
    studentId: string,
    placement: StudentPlacement,
  ): Promise<boolean> {
    if (await this.read.isActiveGuardian(studentId, actor.accountId)) return true;
    if (
      placement.currentMosqueId !== null &&
      (await this.isManager(actor, placement.currentMosqueId))
    ) {
      return true;
    }
    if (placement.currentCircleId === null) return false;
    const circle = await this.read.circle(placement.currentCircleId);
    return circle?.teacherAccountId === actor.accountId;
  }

  private async isManager(actor: Actor, mosqueId: string): Promise<boolean> {
    return (await this.read.managerOf(mosqueId)) === actor.accountId;
  }
}
