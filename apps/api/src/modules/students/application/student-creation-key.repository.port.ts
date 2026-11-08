/** The client's idempotency key of a create-student request and what it created. */
export interface StudentCreationKey {
  idempotencyKey: string;
  studentId: string;
  /** studentCreationFingerprint of the request that created the student. */
  submissionHash: string;
  createdAt: Date;
}

/** Thrown by insert when another request already holds the idempotency key. */
export class StudentCreationKeyTakenError extends Error {
  constructor(readonly idempotencyKey: string) {
    super(`Idempotency key ${idempotencyKey} is already used`);
    this.name = 'StudentCreationKeyTakenError';
  }
}

export interface StudentCreationKeyRepository {
  find(idempotencyKey: string): Promise<StudentCreationKey | null>;
  /**
   * Throws StudentCreationKeyTakenError when the key is already taken (by a concurrent
   * transaction that committed first); the surrounding transaction is then aborted and must be
   * rolled back.
   */
  insert(key: StudentCreationKey): Promise<void>;
}

export const STUDENT_CREATION_KEY_REPOSITORY = Symbol('STUDENT_CREATION_KEY_REPOSITORY');
