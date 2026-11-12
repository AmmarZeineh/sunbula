import type { StudentGender } from '../../../shared/domain/student-gender';

/** The student a notification names, as they are when it is sent. */
export interface NotifiedStudent {
  fullName: string;
  /** Null for a student added before genders were recorded. */
  gender: StudentGender | null;
}

/** Reads what a notification names and who receives it, at send time. */
export interface NotificationDirectory {
  student(studentId: string): Promise<NotifiedStudent | null>;
  circleName(circleId: string): Promise<string | null>;
  /** Push tokens of the devices of the student's active guardians (removed guardians excluded). */
  guardianDeviceTokens(studentId: string): Promise<string[]>;
}

export const NOTIFICATION_DIRECTORY = Symbol('NOTIFICATION_DIRECTORY');
