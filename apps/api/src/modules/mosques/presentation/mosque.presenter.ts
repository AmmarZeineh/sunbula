import type { AccountProfile, IssuedInvite } from '../../identity';
import type { MosqueWithInvite } from '../application/mosque-with-invite';
import type { Mosque } from '../domain/mosque';
import type { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import type { MosqueDto, MosqueWithInviteDto } from './admin-mosques.dto';

export function presentMosque(mosque: Mosque, manager: AccountProfile): MosqueDto {
  return {
    id: mosque.id,
    name: mosque.name,
    status: mosque.status,
    managerAccountId: mosque.managerAccountId,
    managerPhone: manager.phone,
    managerName: manager.fullName,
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
export function presentMosqueWithInvite(
  result: MosqueWithInvite,
  manager: AccountProfile,
): MosqueWithInviteDto {
  const mosque = presentMosque(result.mosque, manager);
  return result.invite ? { mosque, invite: presentInvite(result.invite) } : { mosque };
}
