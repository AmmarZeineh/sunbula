import type { IssuedInvite, WithheldInvite } from '../../identity';
import type { CircleWithInvite, TaughtCircle } from '../application/circle-with-invite';
import type { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import type { CircleDto, CircleWithInviteDto, ReissuedTeacherInviteDto } from './circles.dto';

export function presentCircle({ circle, teacher }: TaughtCircle): CircleDto {
  return {
    id: circle.id,
    mosqueId: circle.mosqueId,
    name: circle.name,
    teacherAccountId: circle.teacherAccountId,
    teacherPhone: teacher.phone,
    teacherName: teacher.fullName,
    scheduleDays: [...circle.scheduleDays],
    status: circle.status,
    createdAt: circle.createdAt.toISOString(),
    archivedAt: circle.archivedAt?.toISOString() ?? null,
  };
}

export function presentInvite(invite: IssuedInvite): IssuedInviteDto {
  return {
    code: invite.code,
    expiresAt: invite.expiresAt.toISOString(),
    whatsappUrl: invite.whatsappUrl,
    message: invite.message,
  };
}

/** `invite` / `inviteWithheld` are omitted entirely (not null) when not set. */
export function presentCircleWithInvite(result: CircleWithInvite): CircleWithInviteDto {
  const circle = presentCircle(result);
  if (result.invite) return { circle, invite: presentInvite(result.invite) };
  if (result.inviteWithheld) return { circle, inviteWithheld: true };
  return { circle };
}

export function presentReissuedInvite(
  result: IssuedInvite | WithheldInvite,
): ReissuedTeacherInviteDto {
  return 'inviteWithheld' in result ? { inviteWithheld: true } : presentInvite(result);
}
