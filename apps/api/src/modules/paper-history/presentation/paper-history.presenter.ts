import type { PaperHistoryEntry } from '../domain/paper-history-entry';
import type { PaperHistoryEntryDto } from './paper-history.dto';

export function presentPaperHistoryEntry(entry: PaperHistoryEntry): PaperHistoryEntryDto {
  const props = entry.toProps();
  return {
    id: props.id,
    studentId: props.studentId,
    mosqueId: props.mosqueId,
    kind: props.kind,
    number: props.number,
    status: props.revokedAt === null ? 'ACTIVE' : 'REVOKED',
    enteredBy: props.enteredBy,
    enteredAt: props.enteredAt.toISOString(),
    revokedAt: props.revokedAt?.toISOString() ?? null,
    revokedBy: props.revokedBy,
  };
}
