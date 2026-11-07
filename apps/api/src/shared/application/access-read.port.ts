/** Mirrors the Mosque status column; shared code may not import the mosques module. */
export type MosqueAccessStatus = 'ACTIVE' | 'DEACTIVATED';

/**
 * Read model behind AccessPolicy. Task 8 backs the admin flag, Task 9 the mosque lookups;
 * Tasks 10–12 add the circle, student and guardian lookups their rules need.
 */
export interface AccessReadPort {
  isPlatformAdmin(accountId: string): Promise<boolean>;
  /** The current manager's account id, or null when the mosque does not exist. */
  managerOf(mosqueId: string): Promise<string | null>;
  /** Null when the mosque does not exist. */
  mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null>;
}

export const ACCESS_READ_PORT = Symbol('ACCESS_READ_PORT');
