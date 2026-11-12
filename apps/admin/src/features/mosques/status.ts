import type { MosqueResponse } from 'contracts';
import { ar } from '../../core/i18n/ar';

/** The three statuses of spec §3.2: deactivated wins; an active mosque waits for its manager. */
export function mosqueStatus(m: MosqueResponse): { tone: 'ok' | 'wait' | 'off'; label: string } {
  if (m.status === 'DEACTIVATED') return { tone: 'off', label: ar.mosques.deactivated };
  if (!m.managerJoined) return { tone: 'wait', label: ar.mosques.waiting };
  return { tone: 'ok', label: ar.mosques.active };
}
