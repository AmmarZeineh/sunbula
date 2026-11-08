/** Reads what a notification names and who receives it, at send time. */
export interface NotificationDirectory {
  studentName(studentId: string): Promise<string | null>;
  circleName(circleId: string): Promise<string | null>;
  /** Push tokens of the devices of the student's active guardians (removed guardians excluded). */
  guardianDeviceTokens(studentId: string): Promise<string[]>;
}

export const NOTIFICATION_DIRECTORY = Symbol('NOTIFICATION_DIRECTORY');
