import type { Guardianship } from '../domain/guardianship';

/** An active guardian as shown with the student. */
export interface GuardianView {
  accountId: string;
  /** E.164. */
  phone: string;
  /** Null while the guardian's account has no name. */
  fullName: string | null;
  addedAt: Date;
}

/** A student the account is an active guardian of, as needed for the GUARDIAN role. */
export interface GuardedStudent {
  studentId: string;
  studentName: string;
  /** The student's current (or last) mosque; null when the student has none. */
  mosqueName: string | null;
}

export interface GuardianshipRepository {
  findActive(studentId: string, accountId: string): Promise<Guardianship | null>;
  countActive(studentId: string): Promise<number>;
  /** Oldest first. */
  listActiveWithAccounts(studentId: string): Promise<GuardianView[]>;
  /** Oldest guardianship first. */
  listActiveStudentsOf(accountId: string): Promise<GuardedStudent[]>;
  /** Inserts a new guardianship or updates an existing one. */
  save(guardianship: Guardianship): Promise<void>;
}

export const GUARDIANSHIP_REPOSITORY = Symbol('GUARDIANSHIP_REPOSITORY');
