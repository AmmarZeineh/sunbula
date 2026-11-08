import type { Clock } from '../../../shared/domain/clock';
import { newId } from '../../../shared/domain/ids';

export interface TeacherAssignmentProps {
  id: string;
  circleId: string;
  accountId: string;
  startedAt: Date;
  /** Exclusive; null while the account is the circle's teacher. */
  endedAt: Date | null;
}

/**
 * One stay of an account as a circle's teacher. A circle has exactly one open assignment, the
 * one of its current teacher; handing the circle over ends it and opens the next at the same
 * instant. Offline records are authorized by who taught the circle when they were made.
 */
export class TeacherAssignment {
  private constructor(private props: TeacherAssignmentProps) {}

  static start(input: { circleId: string; accountId: string }, clock: Clock): TeacherAssignment {
    return new TeacherAssignment({
      id: newId(),
      circleId: input.circleId,
      accountId: input.accountId,
      startedAt: clock.now(),
      endedAt: null,
    });
  }

  static restore(props: TeacherAssignmentProps): TeacherAssignment {
    return new TeacherAssignment({ ...props });
  }

  get id(): string {
    return this.props.id;
  }
  get circleId(): string {
    return this.props.circleId;
  }
  get accountId(): string {
    return this.props.accountId;
  }
  get isOpen(): boolean {
    return this.props.endedAt === null;
  }

  /** Whether the account taught the circle at the instant: startedAt <= at < endedAt. */
  covers(at: Date): boolean {
    const time = at.getTime();
    if (time < this.props.startedAt.getTime()) return false;
    return this.props.endedAt === null || time < this.props.endedAt.getTime();
  }

  /** Idempotent: an ended assignment keeps its end. */
  end(clock: Clock): void {
    if (this.props.endedAt === null) this.props.endedAt = clock.now();
  }

  toProps(): TeacherAssignmentProps {
    return { ...this.props };
  }
}
