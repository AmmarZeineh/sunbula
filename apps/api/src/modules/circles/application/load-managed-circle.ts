import type { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import { circleNotFound } from '../../../shared/domain/circle-errors';
import type { Circle } from '../domain/circle';
import type { CircleRepository } from './circle.repository.port';

/**
 * Loads and locks a circle for a manager write (inside the write's transaction): 404
 * CIRCLE_NOT_FOUND, then the manager rule on the circle's mosque, then 409 MOSQUE_DEACTIVATED.
 */
export async function loadCircleForManagerWrite(
  access: AccessPolicy,
  circles: CircleRepository,
  actor: Actor,
  circleId: string,
): Promise<Circle> {
  const circle = await circles.findByIdForUpdate(circleId);
  if (!circle) throw circleNotFound();
  await access.assertManagerOf(actor, circle.mosqueId);
  await access.assertMosqueWritable(circle.mosqueId);
  return circle;
}
