/** Mirrors the Mosque status column; shared code may not import the mosques module. */
export type MosqueAccessStatus = 'ACTIVE' | 'DEACTIVATED';

/** Mirrors the Circle columns AccessPolicy needs; shared code may not import the circles module. */
export interface CircleAccess {
  mosqueId: string;
  teacherAccountId: string;
  status: 'ACTIVE' | 'ARCHIVED';
}

/**
 * Read model behind AccessPolicy. Task 8 backs the admin flag, Task 9 the mosque lookups,
 * Task 10 the circle lookup; Tasks 11–12 add the student and guardian lookups their rules need.
 */
export interface AccessReadPort {
  isPlatformAdmin(accountId: string): Promise<boolean>;
  /** The current manager's account id, or null when the mosque does not exist. */
  managerOf(mosqueId: string): Promise<string | null>;
  /** Null when the mosque does not exist. */
  mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null>;
  /** Null when the circle does not exist. */
  circle(circleId: string): Promise<CircleAccess | null>;
}

export const ACCESS_READ_PORT = Symbol('ACCESS_READ_PORT');
