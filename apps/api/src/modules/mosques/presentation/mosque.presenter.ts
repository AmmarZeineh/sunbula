import type { IssuedInvite } from '../../identity';
import type { ManagedMosque, MosqueWithInvite } from '../application/mosque-with-invite';
import type { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import type { MosqueDto, MosqueWithInviteDto } from './admin-mosques.dto';

export function presentMosque({ mosque, manager }: ManagedMosque): MosqueDto {
  return {
    id: mosque.id,
    name: mosque.name,
    status: mosque.status,
    managerAccountId: mosque.managerAccountId,
    managerPhone: manager.phone,
    managerName: manager.fullName,
    managerJoined: manager.hasPassword,
    createdAt: mosque.createdAt.toISOString(),
    deactivatedAt: mosque.deactivatedAt?.toISOString() ?? null,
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

/** `invite` is omitted entirely (not null) when no invite was issued. */
export function presentMosqueWithInvite(result: MosqueWithInvite): MosqueWithInviteDto {
  const mosque = presentMosque(result);
  return result.invite ? { mosque, invite: presentInvite(result.invite) } : { mosque };
}
