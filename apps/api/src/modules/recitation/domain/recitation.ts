import type { Clock } from '../../../shared/domain/clock';
import type { EditableRecord } from '../../../shared/domain/edit-window';
import { newId } from '../../../shared/domain/ids';
import type { Grade } from '../../../shared/domain/labels.ar';
import type { RevisionSnapshot } from '../../../shared/domain/revision';
import type { AyahRange, MushafIndex } from '../../quran';
import { noteTooLong } from './errors';
import { type Mistake, parseMistakes, sameMistakes } from './mistake';
import { submissionFingerprint } from './submission-fingerprint';

export const NOTE_MAX_LENGTH = 1000;

/** What the teacher enters: replaced as a whole by a correction. */
export interface RecitationContentInput {
  range: AyahRange;
  grade: Grade;
  note?: string | null;
  mistakes: readonly Mistake[];
}

/** Content checked against the mushaf: note trimmed (blank → null), mistakes in mushaf order. */
interface RecitationContent {
  range: AyahRange;
  /** MushafIndex.globalIndex of range.from / range.to (1..6236), for range queries. */
  fromGlobal: number;
  toGlobal: number;
  grade: Grade;
  note: string | null;
  mistakes: Mistake[];
}

export interface RecitationProps extends RecitationContent {
  id: string;
  /** Chosen by the client per submission; a retry with the same key returns this recitation. */
  idempotencyKey: string;
  /**
   * submissionFingerprint of the request that created it (student, session, content as first
   * submitted); a retry must match it. Corrections never change it.
   */
  submissionHash: string;
  studentId: string;
  /** The student's circle and mosque when it was recorded (what access scopes by). */
  circleId: string;
  mosqueId: string;
  /** The circle's session it was recorded in, if the teacher named one. */
  sessionId: string | null;
  /**
   * Who recorded it first, and when (for one sent later, the time the client says it was
   * recorded); corrections keep both.
   */
  recordedBy: string;
  recordedAt: Date;
  updatedAt: Date;
}

/** A correction's revision: the content before and after, as JSON. */
export interface RecitationChange {
  before: RevisionSnapshot;
  after: RevisionSnapshot;
}

/**
 * 400 INVALID_RANGE / INVALID_AYAH (MushafIndex.assertRange), then the mistakes (see
 * parseMistakes), then NOTE_TOO_LONG.
 */
function parseContent(mushaf: MushafIndex, input: RecitationContentInput): RecitationContent {
  const range: AyahRange = {
    from: { surah: input.range.from.surah, ayah: input.range.from.ayah },
    to: { surah: input.range.to.surah, ayah: input.range.to.ayah },
  };
  mushaf.assertRange(range);
  const mistakes = parseMistakes(mushaf, range, input.mistakes);
  const note = input.note?.trim() || null;
  if (note !== null && note.length > NOTE_MAX_LENGTH) throw noteTooLong(NOTE_MAX_LENGTH);
  return {
    range,
    fromGlobal: mushaf.globalIndex(range.from),
    toGlobal: mushaf.globalIndex(range.to),
    grade: input.grade,
    note,
    mistakes,
  };
}

function sameContent(a: RecitationContent, b: RecitationContent): boolean {
  return (
    a.fromGlobal === b.fromGlobal &&
    a.toGlobal === b.toGlobal &&
    a.grade === b.grade &&
    a.note === b.note &&
    sameMistakes(a.mistakes, b.mistakes)
  );
}

function snapshotOf(content: RecitationContent): RevisionSnapshot {
  return {
    from: { ...content.range.from },
    to: { ...content.range.to },
    grade: content.grade,
    note: content.note,
    mistakes: content.mistakes.map((mistake) => ({ ...mistake })),
  };
}

/**
 * One recitation of a student: the ayah range recited, the overall grade, an optional note
 * and the mistakes on its words. Only data that exists in the mushaf is accepted. Never
 * deleted; a correction replaces the content and the caller keeps a Revision.
 */
export class Recitation {
  private constructor(private props: RecitationProps) {}

  static create(
    input: {
      idempotencyKey: string;
      studentId: string;
      circleId: string;
      mosqueId: string;
      sessionId: string | null;
      recordedBy: string;
      /** When it was recorded in class, if sent later; defaults to now. */
      recordedAt?: Date;
    } & RecitationContentInput,
    mushaf: MushafIndex,
    clock: Clock,
  ): Recitation {
    const content = parseContent(mushaf, input);
    const now = clock.now();
    return new Recitation({
      id: newId(),
      idempotencyKey: input.idempotencyKey,
      submissionHash: submissionFingerprint({
        studentId: input.studentId,
        sessionId: input.sessionId,
        ...content,
      }),
      studentId: input.studentId,
      circleId: input.circleId,
      mosqueId: input.mosqueId,
      sessionId: input.sessionId,
      recordedBy: input.recordedBy,
      recordedAt: input.recordedAt ?? now,
      updatedAt: now,
      ...content,
    });
  }

  static restore(props: RecitationProps): Recitation {
    return new Recitation({ ...props, mistakes: props.mistakes.map((m) => ({ ...m })) });
  }

  get id(): string {
    return this.props.id;
  }
  get studentId(): string {
    return this.props.studentId;
  }
  get circleId(): string {
    return this.props.circleId;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get range(): AyahRange {
    return this.props.range;
  }
  get grade(): Grade {
    return this.props.grade;
  }
  get recordedBy(): string {
    return this.props.recordedBy;
  }
  get recordedAt(): Date {
    return this.props.recordedAt;
  }
  /** Counts toward memorization: every grade but REPEAT. */
  get isPassing(): boolean {
    return this.props.grade !== 'REPEAT';
  }
  get editable(): EditableRecord {
    return {
      recordedBy: this.props.recordedBy,
      recordedAt: this.props.recordedAt,
      mosqueId: this.props.mosqueId,
    };
  }

  /**
   * Whether a submission (validated like a new one) repeats the one that created this
   * recitation: same student, session and content as first submitted, whatever corrections
   * were made since. Mistake order and note padding do not matter.
   */
  isSameSubmission(
    studentId: string,
    input: RecitationContentInput,
    sessionId: string | null,
    mushaf: MushafIndex,
  ): boolean {
    const content = parseContent(mushaf, input);
    return (
      submissionFingerprint({ studentId, sessionId, ...content }) === this.props.submissionHash
    );
  }

  /**
   * Replaces the content, validated like a new recitation. Returns null and changes nothing
   * when the content is the same. The caller checks EditWindow and writes the Revision.
   */
  correct(
    input: RecitationContentInput,
    mushaf: MushafIndex,
    clock: Clock,
  ): RecitationChange | null {
    const content = parseContent(mushaf, input);
    if (sameContent(content, this.props)) return null;
    const before = snapshotOf(this.props);
    this.props = { ...this.props, ...content, updatedAt: clock.now() };
    return { before, after: snapshotOf(content) };
  }

  toProps(): RecitationProps {
    return { ...this.props, mistakes: this.props.mistakes.map((m) => ({ ...m })) };
  }
}
