import type { AccountProfile, IssuedInvite, ResolvedAccount } from '../../identity';
import type { Circle } from '../domain/circle';

/**
 * A circle with its teacher's phone and name, read inside the use case's transaction so a
 * committed write is never followed by a read that could fail.
 */
export interface TaughtCircle {
  circle: Circle;
  teacher: AccountProfile;
}

/** Result of placing a teacher on a circle. */
export interface CircleWithInvite extends TaughtCircle {
  invite?: IssuedInvite;
  /** The teacher holds roles outside this mosque: no code was issued (see AccessPolicy). */
  inviteWithheld?: true;
}

export function withTeacherInvite(
  taught: TaughtCircle,
  teacher: ResolvedAccount,
): CircleWithInvite {
  if (teacher.invite) return { ...taught, invite: teacher.invite };
  if (teacher.inviteWithheld) return { ...taught, inviteWithheld: true };
  return taught;
}
