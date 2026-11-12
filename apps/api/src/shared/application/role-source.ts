/** One role an account holds, as shown by GET /me. Mirrors the `role` schema in contracts/me.ts. */
export type Role =
  | { role: 'ADMIN' }
  | {
      role: 'MANAGER';
      mosqueId: string;
      mosqueName: string;
      activeCircleCount: number;
      activeStudentCount: number;
    }
  | {
      role: 'TEACHER';
      circleId: string;
      circleName: string;
      mosqueId: string;
      mosqueName: string;
      scheduleDays: number[];
    }
  | { role: 'GUARDIAN'; studentId: string; studentName: string; mosqueName: string | null };

/** A module that knows some of an account's roles (admin flag, managed mosques, ...). */
export interface RoleSource {
  /** Only roles in active mosques/circles. */
  listRoles(accountId: string): Promise<Role[]>;
}
