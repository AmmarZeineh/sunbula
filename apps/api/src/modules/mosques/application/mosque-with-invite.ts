import type { IssuedInvite } from '../../identity';
import type { Mosque } from '../domain/mosque';

/** Result of placing a manager on a mosque. */
export interface MosqueWithInvite {
  mosque: Mosque;
  invite?: IssuedInvite;
}
