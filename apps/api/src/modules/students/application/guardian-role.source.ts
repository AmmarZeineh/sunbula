import { Inject, Injectable } from '@nestjs/common';
import type { Role, RoleSource } from '../../../shared/application/role-source';
import {
  GUARDIANSHIP_REPOSITORY,
  type GuardianshipRepository,
} from './guardianship.repository.port';

/**
 * Contributes a GUARDIAN role for each student the account is an active guardian of
 * (not removed). A deactivated student stays listed: the family keeps its child's history.
 */
@Injectable()
export class GuardianRoleSource implements RoleSource {
  constructor(
    @Inject(GUARDIANSHIP_REPOSITORY) private readonly guardianships: GuardianshipRepository,
  ) {}

  async listRoles(accountId: string): Promise<Role[]> {
    const guarded = await this.guardianships.listActiveStudentsOf(accountId);
    return guarded.map((g) => ({
      role: 'GUARDIAN',
      studentId: g.studentId,
      studentName: g.studentName,
      mosqueName: g.mosqueName,
    }));
  }
}
