import { Module, type OnModuleInit } from '@nestjs/common';
import { RoleSourceRegistry } from '../../shared/application/role-source.registry';
import { APP_CONFIG, type AppConfig } from '../../shared/infrastructure/config';
import { CirclesModule } from '../circles';
import { IdentityModule } from '../identity';
import { AddGuardianUseCase } from './application/add-guardian.use-case';
import { AdminCreateTransferCodeUseCase } from './application/admin-create-transfer-code.use-case';
import { AdminListMosqueStudentsUseCase } from './application/admin-list-mosque-students.use-case';
import { CreateStudentUseCase } from './application/create-student.use-case';
import { CreateTransferCodeUseCase } from './application/create-transfer-code.use-case';
import { DeactivateStudentUseCase } from './application/deactivate-student.use-case';
import { GetStudentUseCase } from './application/get-student.use-case';
import { GuardianRoleSource } from './application/guardian-role.source';
import { GUARDIANSHIP_REPOSITORY } from './application/guardianship.repository.port';
import { IssueGuardianInviteUseCase } from './application/issue-guardian-invite.use-case';
import { ListCircleStudentsUseCase } from './application/list-circle-students.use-case';
import { ListMosqueStudentsUseCase } from './application/list-mosque-students.use-case';
import { MoveStudentUseCase } from './application/move-student.use-case';
import { ReactivateStudentUseCase } from './application/reactivate-student.use-case';
import { RedeemTransferUseCase } from './application/redeem-transfer.use-case';
import { RemoveGuardianUseCase } from './application/remove-guardian.use-case';
import { UpdateStudentUseCase } from './application/update-student.use-case';
import { STUDENT_CREATION_KEY_REPOSITORY } from './application/student-creation-key.repository.port';
import { STUDENT_REPOSITORY } from './application/student.repository.port';
import { TransferCodeIssuer } from './application/transfer-code-issuer';
import { TRANSFER_CODE_REPOSITORY } from './application/transfer-code.repository.port';
import { TRANSFER_SETTINGS, type TransferSettings } from './application/transfer-settings.port';
import { PrismaGuardianshipRepository } from './infrastructure/prisma-guardianship.repository';
import { PrismaStudentCreationKeyRepository } from './infrastructure/prisma-student-creation-key.repository';
import { PrismaStudentRepository } from './infrastructure/prisma-student.repository';
import { PrismaTransferCodeRepository } from './infrastructure/prisma-transfer-code.repository';
import { AdminStudentsController } from './presentation/admin-students.controller';
import { StudentsController } from './presentation/students.controller';
import { TransfersController } from './presentation/transfers.controller';

@Module({
  imports: [IdentityModule, CirclesModule],
  controllers: [StudentsController, TransfersController, AdminStudentsController],
  providers: [
    { provide: STUDENT_REPOSITORY, useClass: PrismaStudentRepository },
    { provide: GUARDIANSHIP_REPOSITORY, useClass: PrismaGuardianshipRepository },
    { provide: TRANSFER_CODE_REPOSITORY, useClass: PrismaTransferCodeRepository },
    { provide: STUDENT_CREATION_KEY_REPOSITORY, useClass: PrismaStudentCreationKeyRepository },
    {
      provide: TRANSFER_SETTINGS,
      inject: [APP_CONFIG],
      useFactory: (config: AppConfig): TransferSettings => ({ codePepper: config.invitePepper }),
    },
    CreateStudentUseCase,
    ListCircleStudentsUseCase,
    ListMosqueStudentsUseCase,
    GetStudentUseCase,
    UpdateStudentUseCase,
    MoveStudentUseCase,
    DeactivateStudentUseCase,
    ReactivateStudentUseCase,
    AddGuardianUseCase,
    RemoveGuardianUseCase,
    IssueGuardianInviteUseCase,
    TransferCodeIssuer,
    CreateTransferCodeUseCase,
    AdminCreateTransferCodeUseCase,
    AdminListMosqueStudentsUseCase,
    RedeemTransferUseCase,
    GuardianRoleSource,
  ],
  exports: [STUDENT_REPOSITORY],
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
