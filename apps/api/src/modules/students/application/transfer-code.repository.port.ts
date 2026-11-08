import type { TransferCode } from '../domain/transfer-code';

export interface TransferCodeRepository {
  /** Any code with this hash, whatever its state (used, revoked, expired). */
  findByCodeHash(codeHash: string): Promise<TransferCode | null>;
  /** Revokes, by `by` at `at`, the student's codes that are neither used nor revoked yet. */
  revokeOpenForStudent(studentId: string, by: string, at: Date): Promise<void>;
  save(code: TransferCode): Promise<void>;
}

export const TRANSFER_CODE_REPOSITORY = Symbol('TRANSFER_CODE_REPOSITORY');
