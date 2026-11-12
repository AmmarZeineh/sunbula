import type { MosqueResponse } from 'contracts';
import { phoneMatches } from '../../core/format/phone';

/** Letters typed differently for the same name: alef forms, taa marbuta, alef maqsura, tatweel and diacritics. */
function fold(text: string): string {
  return text
    .replace(/[ً-ٰٟـ]/g, '')
    .replace(/[أإآ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .toLowerCase()
    .trim();
}

/** Spec §3.2: by mosque name, or by the manager's phone in any digits. */
export function searchMosques(mosques: MosqueResponse[], query: string): MosqueResponse[] {
  const q = fold(query);
  if (!q) return mosques;
  return mosques.filter((m) => fold(m.name).includes(q) || phoneMatches(m.managerPhone, query));
}
