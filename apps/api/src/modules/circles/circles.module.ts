import { Module, type OnModuleInit } from '@nestjs/common';
import { RoleSourceRegistry } from '../../shared/application/role-source.registry';
import { IdentityModule } from '../identity';
import { ArchiveCircleUseCase } from './application/archive-circle.use-case';
import { AssignTeacherUseCase } from './application/assign-teacher.use-case';
import { CIRCLE_REPOSITORY } from './application/circle.repository.port';
import { CircleRoleSource } from './application/circle-role.source';
import { CreateCircleUseCase } from './application/create-circle.use-case';
import { IssueTeacherInviteUseCase } from './application/issue-teacher-invite.use-case';
import { ListCirclesUseCase } from './application/list-circles.use-case';
import { UpdateCircleUseCase } from './application/update-circle.use-case';
import { PrismaCircleRepository } from './infrastructure/prisma-circle.repository';
import { CirclesController } from './presentation/circles.controller';

@Module({
  imports: [IdentityModule],
  controllers: [CirclesController],
  providers: [
    { provide: CIRCLE_REPOSITORY, useClass: PrismaCircleRepository },
    CreateCircleUseCase,
    ListCirclesUseCase,
    UpdateCircleUseCase,
    AssignTeacherUseCase,
    ArchiveCircleUseCase,
    IssueTeacherInviteUseCase,
    CircleRoleSource,
  ],
  // The students module places students in circles through this port.
  exports: [CIRCLE_REPOSITORY],
})
export class CirclesModule implements OnModuleInit {
  constructor(
    private readonly roleSources: RoleSourceRegistry,
    private readonly teacherRoles: CircleRoleSource,
  ) {}

  onModuleInit(): void {
    this.roleSources.register(this.teacherRoles);
  }
}
