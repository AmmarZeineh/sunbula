import type { Revision } from '../domain/revision';

/** Append-only store of record corrections, shared by attendance and recitation. */
export interface RevisionRepository {
  add(revision: Revision): Promise<void>;
}

export const REVISION_REPOSITORY = Symbol('REVISION_REPOSITORY');
