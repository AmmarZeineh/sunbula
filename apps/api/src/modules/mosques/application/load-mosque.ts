import { mosqueNotFound } from '../../../shared/domain/mosque-errors';
import type { Mosque } from '../domain/mosque';
import type { MosqueRepository } from './mosque.repository.port';

export async function loadMosque(mosques: MosqueRepository, id: string): Promise<Mosque> {
  const mosque = await mosques.findById(id);
  if (!mosque) throw mosqueNotFound();
  return mosque;
}

/**
 * For writes: locks the mosque row for the rest of the transaction (404 MOSQUE_NOT_FOUND). Lock
 * order: the mosque before its circles and before any account.
 */
export async function loadMosqueForUpdate(mosques: MosqueRepository, id: string): Promise<Mosque> {
  const mosque = await mosques.findByIdForUpdate(id);
  if (!mosque) throw mosqueNotFound();
  return mosque;
}
