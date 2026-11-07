import type { IssuedInvite } from '../../identity';
import type { Circle } from '../domain/circle';

/** Result of placing a teacher on a circle. */
export interface CircleWithInvite {
  circle: Circle;
  invite?: IssuedInvite;
}
