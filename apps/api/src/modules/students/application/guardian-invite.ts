import type { IssuedInvite, ResolvedAccount } from '../../identity';

/** What adding one guardian number handed out. */
export interface InviteOutcome {
  /** Only when the guardian account has no password yet. */
  invite?: IssuedInvite;
  /** The guardian holds roles outside this mosque: no code was issued (see AccessPolicy). */
  inviteWithheld?: true;
}

export interface GuardianInvite extends InviteOutcome {
  /** E.164. */
  phone: string;
}

export function inviteOutcome(guardian: ResolvedAccount): InviteOutcome {
  if (guardian.invite) return { invite: guardian.invite };
  if (guardian.inviteWithheld) return { inviteWithheld: true };
  return {};
}
