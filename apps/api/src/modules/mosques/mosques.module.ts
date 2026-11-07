import { Module, type OnModuleInit } from '@nestjs/common';
import { RoleSourceRegistry } from '../../shared/application/role-source.registry';
import { IdentityModule } from '../identity';
import { CreateMosqueUseCase } from './application/create-mosque.use-case';
import { DeactivateMosqueUseCase } from './application/deactivate-mosque.use-case';
import { IssueManagerInviteUseCase } from './application/issue-manager-invite.use-case';
import { ListMosquesUseCase } from './application/list-mosques.use-case';
import { ManagerAccountResolver } from './application/manager-account.resolver';
import { MOSQUE_REPOSITORY } from './application/mosque.repository.port';
import { MosqueRoleSource } from './application/mosque-role.source';
import { ReactivateMosqueUseCase } from './application/reactivate-mosque.use-case';
import { RenameMosqueUseCase } from './application/rename-mosque.use-case';
import { ReplaceManagerUseCase } from './application/replace-manager.use-case';
import { PrismaMosqueRepository } from './infrastructure/prisma-mosque.repository';
import { AdminMosquesController } from './presentation/admin-mosques.controller';

@Module({
  imports: [IdentityModule],
  controllers: [AdminMosquesController],
  providers: [
    { provide: MOSQUE_REPOSITORY, useClass: PrismaMosqueRepository },
    ManagerAccountResolver,
    CreateMosqueUseCase,
    ListMosquesUseCase,
    RenameMosqueUseCase,
    DeactivateMosqueUseCase,
    ReactivateMosqueUseCase,
    ReplaceManagerUseCase,
    IssueManagerInviteUseCase,
    MosqueRoleSource,
  ],
})
export class MosquesModule implements OnModuleInit {
  constructor(
    private readonly roleSources: RoleSourceRegistry,
    private readonly managerRoles: MosqueRoleSource,
  ) {}

  onModuleInit(): void {
    this.roleSources.register(this.managerRoles);
  }
}
