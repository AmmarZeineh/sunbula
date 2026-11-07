import { DomainError } from '../../../shared/domain/domain-error';
import type { RecitationPosition } from './recitation.repository.port';

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SEPARATOR = '|';

function invalidCursor(): DomainError {
  return new DomainError('INVALID_CURSOR', 'The cursor is not valid', 'validation');
}

/**
 * The opaque `cursor` of the recitation list: base64url of the last returned recitation's
 * recordedAt (ISO) and id. Clients pass it back unchanged.
 */
export const RecitationCursor = {
  encode(position: RecitationPosition): string {
    const raw = `${position.recordedAt.toISOString()}${SEPARATOR}${position.id}`;
    return Buffer.from(raw, 'utf8').toString('base64url');
  },

  /** 400 INVALID_CURSOR for anything encode did not produce. */
  decode(cursor: string): RecitationPosition {
    const [iso, id, ...rest] = Buffer.from(cursor, 'base64url').toString('utf8').split(SEPARATOR);
    if (iso === undefined || id === undefined || rest.length > 0 || !UUID.test(id)) {
      throw invalidCursor();
    }
    const recordedAt = new Date(iso);
    if (Number.isNaN(recordedAt.getTime()) || recordedAt.toISOString() !== iso) {
      throw invalidCursor();
    }
    return { recordedAt, id: id.toLowerCase() };
  },
};
