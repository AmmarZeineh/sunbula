import type { IssuedInvite } from '../../identity';
import type { MosqueWithInvite } from '../application/mosque-with-invite';
import type { Mosque } from '../domain/mosque';
import type { IssuedInviteDto, MosqueDto, MosqueWithInviteDto } from './admin-mosques.dto';

export function presentMosque(mosque: Mosque): MosqueDto {
  return {
    id: mosque.id,
    name: mosque.name,
    status: mosque.status,
    managerAccountId: mosque.managerAccountId,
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
  const mosque = presentMosque(result.mosque);
  return result.invite ? { mosque, invite: presentInvite(result.invite) } : { mosque };
}
