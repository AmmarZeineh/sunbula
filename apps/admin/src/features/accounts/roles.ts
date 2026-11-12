import type { Role } from 'contracts';
import { ar } from '../../core/i18n/ar';

/** A role as one plain line (spec §3.6: "معلّم في مسجد النور"). */
export function roleLine(role: Role): string {
  switch (role.role) {
    case 'ADMIN':
      return ar.accounts.admin;
    case 'MANAGER':
      return ar.accounts.manager(role.mosqueName);
    case 'TEACHER':
      return ar.accounts.teacher(role.mosqueName);
    case 'GUARDIAN':
      return ar.accounts.guardian(role.studentName, role.mosqueName);
  }
}
