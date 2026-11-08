import type { Revision } from '../domain/revision';

/** Append-only store of record changes, shared by attendance, recitation and students. */
export interface RevisionRepository {
  add(revision: Revision): Promise<void>;
}

export const REVISION_REPOSITORY = Symbol('REVISION_REPOSITORY');
