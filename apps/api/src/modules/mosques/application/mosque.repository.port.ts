import type { Mosque } from '../domain/mosque';

export interface MosqueRepository {
  findById(id: string): Promise<Mosque | null>;
  /** Every mosque, active and deactivated, oldest first. */
  list(): Promise<Mosque[]>;
  /** Active mosques whose current manager is the account, oldest first. */
  listActiveManagedBy(accountId: string): Promise<Mosque[]>;
  /** Inserts a new mosque or updates an existing one. */
  save(mosque: Mosque): Promise<void>;
}

export const MOSQUE_REPOSITORY = Symbol('MOSQUE_REPOSITORY');
