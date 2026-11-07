import type { Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';

export interface EnrollmentProps {
  id: string;
  studentId: string;
  circleId: string;
  mosqueId: string;
  startedAt: Date;
  endedAt: Date | null;
}

/** One stay of a student in a circle. Ended, never deleted: it is the student's history. */
export class Enrollment {
  private constructor(private props: EnrollmentProps) {}

  static open(
    input: { studentId: string; circleId: string; mosqueId: string },
    clock: Clock,
  ): Enrollment {
    return new Enrollment({ id: newId(), ...input, startedAt: clock.now(), endedAt: null });
  }

  static restore(props: EnrollmentProps): Enrollment {
    return new Enrollment({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get circleId(): string {
    return this.props.circleId;
  }
  get mosqueId(): string {
    return this.props.mosqueId;
  }
  get isOpen(): boolean {
    return this.props.endedAt === null;
  }

  /** Idempotent: a repeated call keeps the first end time. */
  end(clock: Clock): void {
    if (this.isOpen) this.props.endedAt = clock.now();
  }

  toProps(): EnrollmentProps {
    return { ...this.props };
  }
}
