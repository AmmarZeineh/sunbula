import type { Clock } from '../../../shared/domain/clock';
import type { EditableRecord } from '../../../shared/domain/edit-window';
import { newId } from '../../../shared/domain/ids';
import type { AttendanceStatus } from '../../../shared/domain/labels.ar';

export interface AttendanceRecordProps {
  id: string;
  sessionId: string;
  studentId: string;
  /** The session's (circle's) mosque: what canViewRecord and EditWindow scope by. */
  mosqueId: string;
  status: AttendanceStatus;
  /** Who saved it first, and when; corrections keep both. */
  recordedBy: string;
  recordedAt: Date;
  updatedAt: Date;
}

/** A student's attendance at one session; one per session and student. Never deleted. */
export class AttendanceRecord {
  private constructor(private props: AttendanceRecordProps) {}

  static record(
    input: {
      sessionId: string;
      studentId: string;
      mosqueId: string;
      status: AttendanceStatus;
      recordedBy: string;
    },
    clock: Clock,
  ): AttendanceRecord {
    const now = clock.now();
    return new AttendanceRecord({ id: newId(), ...input, recordedAt: now, updatedAt: now });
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

  toProps(): AttendanceRecordProps {
    return { ...this.props };
  }
}
