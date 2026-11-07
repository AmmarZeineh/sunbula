import type { IssuedInvite } from '../../identity';
import type { CircleWithInvite } from '../application/circle-with-invite';
import type { Circle } from '../domain/circle';
import type { CircleDto, CircleWithInviteDto, TeacherInviteDto } from './circles.dto';

export function presentCircle(circle: Circle): CircleDto {
  return {
    id: circle.id,
    mosqueId: circle.mosqueId,
    name: circle.name,
    teacherAccountId: circle.teacherAccountId,
    scheduleDays: [...circle.scheduleDays],
    status: circle.status,
    createdAt: circle.createdAt.toISOString(),
    archivedAt: circle.archivedAt?.toISOString() ?? null,
  };
}

export function presentInvite(invite: IssuedInvite): TeacherInviteDto {
  return {
    code: invite.code,
    expiresAt: invite.expiresAt.toISOString(),
    whatsappUrl: invite.whatsappUrl,
    message: invite.message,
  };
}

/** `invite` is omitted entirely (not null) when no invite was issued. */
export function presentCircleWithInvite(result: CircleWithInvite): CircleWithInviteDto {
  const circle = presentCircle(result.circle);
  return result.invite ? { circle, invite: presentInvite(result.invite) } : { circle };
}
