import type { Clock } from '../../../shared/domain/clock';
import type { EditableRecord } from '../../../shared/domain/edit-window';
import { newId } from '../../../shared/domain/ids';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';
import type { RevisionSnapshot } from '../../../shared/domain/revision';

export interface AttendanceRecordProps {
  id: string;
  sessionId: string;
  studentId: string;
  /** The session's (circle's) mosque: what canViewRecord and EditWindow scope by. */
  mosqueId: string;
  status: AttendanceStatus;
  /**
   * Who saved it first, and when (for an offline write, the time the client says it was made);
   * corrections keep both, the circle's teacher's offline record replaces both (replaceBy).
   */
  recordedBy: string;
  recordedAt: Date;
  /** When the server last stored a change of it. */
  updatedAt: Date;
  /**
   * When the server received the write that made recordedBy its recorder: its creation, or the
   * circle's teacher's offline record that took it over. Corrections keep it.
   */
  arrivedAt: Date;
  /** The client's id of the last offline write applied to it; null if there was none. */
  clientRecordId: string | null;
}

/** What a replacement or offline correction changed, for its Revision. */
export interface AttendanceChange {
  before: RevisionSnapshot;
  after: RevisionSnapshot;
}

/** An offline write of a record: what the client recorded, when, under which client id. */
export interface RecordedAttendance {
  status: AttendanceStatus;
  recordedBy: string;
  recordedAt: Date;
  clientRecordId: string;
}

/** A student's attendance at one session; one per session and student. Never deleted. */
export class AttendanceRecord {
  private constructor(private props: AttendanceRecordProps) {}

  /**
   * A new record. `recordedAt` defaults to now; an offline write gives the client's time and
   * its client id.
   */
  static record(
    input: {
      sessionId: string;
      studentId: string;
      mosqueId: string;
      status: AttendanceStatus;
      recordedBy: string;
      recordedAt?: Date;
      clientRecordId?: string;
    },
    clock: Clock,
  ): AttendanceRecord {
    const now = clock.now();
    return new AttendanceRecord({
      id: newId(),
      sessionId: input.sessionId,
      studentId: input.studentId,
      mosqueId: input.mosqueId,
      status: input.status,
      recordedBy: input.recordedBy,
      recordedAt: input.recordedAt ?? now,
      updatedAt: now,
      arrivedAt: now,
      clientRecordId: input.clientRecordId ?? null,
    });
  }

  static restore(props: AttendanceRecordProps): AttendanceRecord {
    return new AttendanceRecord({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get sessionId(): string {
    return this.props.sessionId;
  }
  get studentId(): string {
    return this.props.studentId;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get status(): AttendanceStatus {
    return this.props.status;
  }
  get isAbsent(): boolean {
    return this.props.status === 'ABSENT';
  }
  get recordedBy(): string {
    return this.props.recordedBy;
  }
  get recordedAt(): Date {
    return this.props.recordedAt;
  }
  get updatedAt(): Date {
    return this.props.updatedAt;
  }
  get arrivedAt(): Date {
    return this.props.arrivedAt;
  }
  get clientRecordId(): string | null {
    return this.props.clientRecordId;
  }
  get editable(): EditableRecord {
    return {
      recordedBy: this.props.recordedBy,
      recordedAt: this.props.recordedAt,
      mosqueId: this.props.mosqueId,
    };
  }

  /** A correction: the caller checks EditWindow and writes the Revision. */
  correct(status: AttendanceStatus, clock: Clock): void {
    this.props.status = status;
    this.props.updatedAt = clock.now();
  }

  /**
   * An offline correction: like correct, also remembering the write's client id. The caller
   * checks EditWindow and writes the Revision.
   */
  correctOffline(status: AttendanceStatus, clientRecordId: string, clock: Clock): AttendanceChange {
    const before = { status: this.props.status, clientRecordId: this.props.clientRecordId };
    this.props.status = status;
    this.props.clientRecordId = clientRecordId;
    this.props.updatedAt = clock.now();
    return { before, after: { status, clientRecordId } };
  }

  /**
   * The circle's teacher's offline record takes the record over from another account: status,
   * recorder, recorded time and client id all become the teacher's (no EditWindow). The caller
   * writes the Revision.
   */
  replaceBy(write: RecordedAttendance, clock: Clock): AttendanceChange {
    const before = this.ownership();
    this.props.status = write.status;
    this.props.recordedBy = write.recordedBy;
    this.props.recordedAt = write.recordedAt;
    this.props.clientRecordId = write.clientRecordId;
    this.props.updatedAt = clock.now();
    this.props.arrivedAt = this.props.updatedAt;
    return { before, after: this.ownership() };
  }

  toProps(): AttendanceRecordProps {
    return { ...this.props };
  }

  private ownership(): RevisionSnapshot {
    return {
      status: this.props.status,
      recordedBy: this.props.recordedBy,
      recordedAt: this.props.recordedAt.toISOString(),
      clientRecordId: this.props.clientRecordId,
    };
  }
}
