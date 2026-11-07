import type { IssuedInvite, ResolvedAccount } from '../../identity';
import type { Circle } from '../domain/circle';

/** Result of placing a teacher on a circle. */
export interface CircleWithInvite {
  circle: Circle;
  invite?: IssuedInvite;
  /** The teacher holds roles outside this mosque: no code was issued (see AccessPolicy). */
  inviteWithheld?: true;
}

export function withTeacherInvite(circle: Circle, teacher: ResolvedAccount): CircleWithInvite {
  if (teacher.invite) return { circle, invite: teacher.invite };
  if (teacher.inviteWithheld) return { circle, inviteWithheld: true };
  return { circle };
}
