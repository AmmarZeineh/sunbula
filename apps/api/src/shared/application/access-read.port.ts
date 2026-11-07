/**
 * Read model behind AccessPolicy. Task 8 backs only the admin flag; Tasks 9–12 add the
 * mosque, circle, student and guardian lookups their rules need.
 */
export interface AccessReadPort {
  isPlatformAdmin(accountId: string): Promise<boolean>;
}

export const ACCESS_READ_PORT = Symbol('ACCESS_READ_PORT');
