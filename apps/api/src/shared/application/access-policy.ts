import { Inject, Injectable } from '@nestjs/common';
import { accountAlreadyActive } from '../domain/account-errors';
import { circleArchived, circleNotFound } from '../domain/circle-errors';
import { DomainError } from '../domain/domain-error';
import { mosqueDeactivated, mosqueNotFound } from '../domain/mosque-errors';
import { studentNotFound } from '../domain/student-errors';
import {
  ACCESS_READ_PORT,
  type AccessReadPort,
  type StudentPlacement,
  type TeachingStint,
} from './access-read.port';
import type { Actor } from './actor';

export interface RecordScope {
  studentId: string;
  mosqueId: string;
}

/**
 * How much of a student the actor may see: `current` for guardians and the student's current
 * manager or teacher, `history` for the manager of a mosque the student only used to attend.
 */
export type StudentViewScope = 'current' | 'history';

/** Why the actor may release a student to another mosque (see transferReleaseRole). */
export type TransferReleaseRole = 'guardian' | 'manager';

/** `withhold`: the request succeeds without an invite code (see reissueInviteDecision). */
export type InviteDecision = 'issue' | 'withhold';

/** The account an invite would be reissued for. */
export interface InviteTarget {
  accountId: string;
  hasPassword: boolean;
}

/**
 * Who may write a circle's records made at some instant (see AccessPolicy.recordingAccess).
 * Every check is in memory.
 */
export interface RecordingAccess {
  readonly mosqueId: string;
  /** The circle is archived now (writes answer 409 CIRCLE_ARCHIVED). */
  readonly isArchived: boolean;
  /** The actor manages the circle's mosque now. */
  readonly isManager: boolean;
  /** The account taught the circle at the instant (a handover instant is the new teacher's). */
  wasTeacherOf(accountId: string, at: Date): boolean;
  actorTaughtAt(at: Date): boolean;
  /** A record made at the instant passes: the actor taught the circle then or manages it now. */
  mayRecordAt(at: Date): boolean;
}

function stintCovers(stint: TeachingStint, at: Date): boolean {
  if (stint.startedAt.getTime() > at.getTime()) return false;
  return stint.endedAt === null || at.getTime() < stint.endedAt.getTime();
}

/** 403 NOT_ALLOWED, as every rule here answers it. */
export function notAllowed(): DomainError {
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
   * Called after assertPlatformAdmin, once the account is known (404 first): the platform admin
   * is the trust root for lost access and may have an invite code issued for any account, with
   * or without a password and whatever its roles, except a platform admin's (403 NOT_ALLOWED).
   */
  async assertAdminMayInvite(accountId: string): Promise<void> {
    if (await this.read.isPlatformAdmin(accountId)) throw notAllowed();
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

  /**
   * Whether the actor is the mosque's current manager (false for an unknown mosque); for rules
   * that are not a plain allow/deny, such as EditWindow.
   */
  async isManagerOf(actor: Actor, mosqueId: string): Promise<boolean> {
    return this.isManager(actor, mosqueId);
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
   * Reads of a circle's sessions and attendance sheets: the rule of assertCanTeach, except that
   * the manager of the circle's mosque may also read an archived circle (its last teacher gets
   * 409 CIRCLE_ARCHIVED, checked after authorization). Allowed in a deactivated mosque.
   */
  async assertCanReadCircle(actor: Actor, circleId: string): Promise<void> {
    const circle = await this.read.circle(circleId);
    if (circle === null) throw circleNotFound();
    const isManager = await this.isManager(actor, circle.mosqueId);
    if (!isManager && circle.teacherAccountId !== actor.accountId) throw notAllowed();
    if (circle.status === 'ARCHIVED' && !isManager) throw circleArchived();
  }

  /**
   * For writes of records made earlier, possibly offline (attendance, recitations), which are
   * judged at the time each record was made. 404 CIRCLE_NOT_FOUND; 403 NOT_ALLOWED unless the
   * actor manages the circle's mosque now or taught the circle at some time (its teacher
   * history, loaded once). Whether a given record passes is then RecordingAccess.mayRecordAt.
   * The circle's state at arrival (archived, mosque deactivated) is left to the caller, so that
   * a retry of a write already applied can still be answered.
   */
  async recordingAccess(actor: Actor, circleId: string): Promise<RecordingAccess> {
    const circle = await this.read.circle(circleId);
    if (circle === null) throw circleNotFound();
    const isManager = await this.isManager(actor, circle.mosqueId);
    const history = await this.read.teachingHistory(circleId);
    if (!isManager && !history.some((stint) => stint.accountId === actor.accountId)) {
      throw notAllowed();
    }
    const wasTeacherOf = (accountId: string, at: Date): boolean =>
      history.some((stint) => stint.accountId === accountId && stintCovers(stint, at));
    return {
      mosqueId: circle.mosqueId,
      isArchived: circle.status === 'ARCHIVED',
      isManager,
      wasTeacherOf,
      actorTaughtAt: (at) => wasTeacherOf(actor.accountId, at),
      mayRecordAt: (at) => isManager || wasTeacherOf(actor.accountId, at),
    };
  }

  /**
   * The actor may see the student: an active guardian, the manager of the student's current
   * mosque, the teacher of their current circle, or the manager of any mosque in their
   * enrollment history (an old mosque still sees the student it taught). 404 STUDENT_NOT_FOUND
   * for an unknown id, 403 NOT_ALLOWED otherwise. Platform admins do not bypass this.
   */
  async assertCanViewStudent(actor: Actor, studentId: string): Promise<void> {
    await this.studentViewScope(actor, studentId);
  }

  /**
   * The actor gets the current view of the student (see studentViewScope): its placement and
   * guardians. 403 NOT_ALLOWED for the history view.
   */
  async assertCurrentViewOfStudent(actor: Actor, studentId: string): Promise<void> {
    if ((await this.studentViewScope(actor, studentId)) !== 'current') throw notAllowed();
  }

  /** Same rule and errors as assertCanViewStudent, telling which view the actor gets. */
  async studentViewScope(actor: Actor, studentId: string): Promise<StudentViewScope> {
    const placement = await this.read.studentPlacement(studentId);
    if (placement === null) throw studentNotFound();
    if (await this.hasCurrentAccess(actor, studentId, placement)) return 'current';
    for (const mosqueId of await this.read.enrollmentMosqueIds(studentId)) {
      if (await this.isManager(actor, mosqueId)) return 'history';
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

  /**
   * The actor may release the student to another mosque (create a transfer code): an active
   * guardian (holding the code is the family's consent) or the manager of the student's current
   * mosque. Not the teacher, a former mosque's manager or a platform admin. 404
   * STUDENT_NOT_FOUND, 403 NOT_ALLOWED. Tells which, since only the manager's request is a
   * write of that mosque (assertMosqueWritable).
   */
  async transferReleaseRole(actor: Actor, studentId: string): Promise<TransferReleaseRole> {
    const placement = await this.read.studentPlacement(studentId);
    if (placement === null) throw studentNotFound();
    if (await this.read.isActiveGuardian(studentId, actor.accountId)) return 'guardian';
    if (
      placement.currentMosqueId !== null &&
      (await this.isManager(actor, placement.currentMosqueId))
    ) {
      return 'manager';
    }
    throw notAllowed();
  }

  /**
   * Whether an invite code may be handed to the actor for an account that is being given a role
   * in `mosqueId`. A code lets its holder set the account's password, so nobody may obtain one
   * for an account that ranks above them:
   * - never for a platform admin or an account with any role outside the mosque;
   * - the mosque's manager: any account whose existing roles all lie in the mosque;
   * - anyone else (a teacher): only an account with no roles, or only guardian roles of students
   *   in the mosque (not the manager, not another teacher).
   * A brand-new account has no roles. When refused, the role is still given but no code is
   * issued and the account's open invite stays valid.
   */
  async mayInviteNewRoleHolder(
    actor: Actor,
    accountId: string,
    mosqueId: string,
  ): Promise<boolean> {
    if (!(await this.read.accountRolesConfinedToMosque(accountId, mosqueId))) return false;
    if (await this.isManager(actor, mosqueId)) return true;
    return !(await this.read.accountIsStaff(accountId));
  }

  /**
   * Called after the caller's own authorization, before a mosque-level reissue (manager or
   * teacher route) of an invite for an account that holds a role in `mosqueId`:
   * - no password yet: `issue` when mayInviteNewRoleHolder allows it, else `withhold`;
   * - has a password: 409 ACCOUNT_ALREADY_ACTIVE for everyone. A code would let its holder set
   *   a new password, so resets go only through the platform admin
   *   (POST /admin/accounts/:accountId/invite, AdminIssueInviteUseCase).
   */
  async reissueInviteDecision(
    actor: Actor,
    target: InviteTarget,
    mosqueId: string,
  ): Promise<InviteDecision> {
    if (target.hasPassword) throw accountAlreadyActive();
    return (await this.mayInviteNewRoleHolder(actor, target.accountId, mosqueId))
      ? 'issue'
      : 'withhold';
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
