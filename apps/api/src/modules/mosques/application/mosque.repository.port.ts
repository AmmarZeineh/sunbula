import type { Mosque } from '../domain/mosque';

/** An active mosque the account manages, with the counts the MANAGER role shows. */
export interface ManagedMosqueSummary {
  mosqueId: string;
  mosqueName: string;
  /** The mosque's ACTIVE circles. */
  activeCircleCount: number;
  /** ACTIVE students whose current mosque is this one. */
  activeStudentCount: number;
}

export interface MosqueRepository {
  findById(id: string): Promise<Mosque | null>;
  /**
   * Like findById, but locks the mosque row (SELECT ... FOR NO KEY UPDATE) until the surrounding
   * transaction ends, so admin edits of one mosque run one after another (save writes every
   * column). Inserts of rows that reference the mosque do not wait for it.
   */
  findByIdForUpdate(id: string): Promise<Mosque | null>;
  /** Every mosque, active and deactivated, oldest first. */
  list(): Promise<Mosque[]>;
  /** Active mosques whose current manager is the account, oldest first, in one query. */
  listActiveManagedBy(accountId: string): Promise<ManagedMosqueSummary[]>;
  /** Inserts a new mosque or updates an existing one. */
  save(mosque: Mosque): Promise<void>;
}

export const MOSQUE_REPOSITORY = Symbol('MOSQUE_REPOSITORY');
