import type { AccountProfile, IssuedInvite } from '../../identity';
import type { Mosque } from '../domain/mosque';

/**
 * A mosque with its manager's phone and name, read inside the use case's transaction so a
 * committed write is never followed by a read that could fail.
 */
export interface ManagedMosque {
  mosque: Mosque;
  manager: AccountProfile;
}

/** Result of placing a manager on a mosque. */
export interface MosqueWithInvite extends ManagedMosque {
  invite?: IssuedInvite;
}
