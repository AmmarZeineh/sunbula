import { Inject, Injectable } from '@nestjs/common';
import type { Role, RoleSource } from '../../../shared/application/role-source';
import { MOSQUE_REPOSITORY, type MosqueRepository } from './mosque.repository.port';

/**
 * Contributes a MANAGER role, with its circle and student counts, for each active mosque the
 * account currently manages.
 */
@Injectable()
export class MosqueRoleSource implements RoleSource {
  constructor(@Inject(MOSQUE_REPOSITORY) private readonly mosques: MosqueRepository) {}

  async listRoles(accountId: string): Promise<Role[]> {
    const managed = await this.mosques.listActiveManagedBy(accountId);
    return managed.map((m) => ({
      role: 'MANAGER',
      mosqueId: m.mosqueId,
      mosqueName: m.mosqueName,
      activeCircleCount: m.activeCircleCount,
      activeStudentCount: m.activeStudentCount,
    }));
  }
}
