import { Injectable } from '@nestjs/common';
import type { Role, RoleSource } from './role-source';

/**
 * Collects the RoleSources of all feature modules. Nest has no multi-providers, so instead
 * of one central factory that would have to import every module's source, each module
 * registers its own source from its `onModuleInit` (see IdentityModule). Registration
 * happens during app bootstrap, before any request is served.
 */
@Injectable()
export class RoleSourceRegistry {
  private readonly sources: RoleSource[] = [];

  register(source: RoleSource): void {
    this.sources.push(source);
  }

  async listRoles(accountId: string): Promise<Role[]> {
    const perSource = await Promise.all(this.sources.map((s) => s.listRoles(accountId)));
    return perSource.flat();
  }
}
