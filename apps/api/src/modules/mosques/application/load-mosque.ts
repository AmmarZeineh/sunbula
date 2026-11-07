import { mosqueNotFound } from '../../../shared/domain/mosque-errors';
import type { Mosque } from '../domain/mosque';
import type { MosqueRepository } from './mosque.repository.port';

export async function loadMosque(mosques: MosqueRepository, id: string): Promise<Mosque> {
  const mosque = await mosques.findById(id);
  if (!mosque) throw mosqueNotFound();
  return mosque;
}
