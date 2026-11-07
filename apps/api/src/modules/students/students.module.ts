import { Module, type OnModuleInit } from '@nestjs/common';
import { RoleSourceRegistry } from '../../shared/application/role-source.registry';
import { CirclesModule } from '../circles';
import { IdentityModule } from '../identity';
import { AddGuardianUseCase } from './application/add-guardian.use-case';
import { CreateStudentUseCase } from './application/create-student.use-case';
import { DeactivateStudentUseCase } from './application/deactivate-student.use-case';
import { GetStudentUseCase } from './application/get-student.use-case';
import { GuardianRoleSource } from './application/guardian-role.source';
import { GUARDIANSHIP_REPOSITORY } from './application/guardianship.repository.port';
import { IssueGuardianInviteUseCase } from './application/issue-guardian-invite.use-case';
import { ListCircleStudentsUseCase } from './application/list-circle-students.use-case';
import { ListMosqueStudentsUseCase } from './application/list-mosque-students.use-case';
import { MoveStudentUseCase } from './application/move-student.use-case';
import { RemoveGuardianUseCase } from './application/remove-guardian.use-case';
import { RenameStudentUseCase } from './application/rename-student.use-case';
import { STUDENT_REPOSITORY } from './application/student.repository.port';
import { PrismaGuardianshipRepository } from './infrastructure/prisma-guardianship.repository';
import { PrismaStudentRepository } from './infrastructure/prisma-student.repository';
import { StudentsController } from './presentation/students.controller';

@Module({
  imports: [IdentityModule, CirclesModule],
  controllers: [StudentsController],
  providers: [
    { provide: STUDENT_REPOSITORY, useClass: PrismaStudentRepository },
    { provide: GUARDIANSHIP_REPOSITORY, useClass: PrismaGuardianshipRepository },
    CreateStudentUseCase,
    ListCircleStudentsUseCase,
    ListMosqueStudentsUseCase,
    GetStudentUseCase,
    RenameStudentUseCase,
    MoveStudentUseCase,
    DeactivateStudentUseCase,
    AddGuardianUseCase,
    RemoveGuardianUseCase,
    IssueGuardianInviteUseCase,
    GuardianRoleSource,
  ],
})
export class StudentsModule implements OnModuleInit {
  constructor(
    private readonly roleSources: RoleSourceRegistry,
    private readonly guardianRoles: GuardianRoleSource,
  ) {}

  onModuleInit(): void {
    this.roleSources.register(this.guardianRoles);
  }
}
