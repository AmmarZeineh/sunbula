import { Module, type OnModuleInit } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { ThrottlerModule } from '@nestjs/throttler';
import { ACCESS_TOKEN_VERIFIER } from '../../shared/application/access-token-verifier.port';
import { RoleSourceRegistry } from '../../shared/application/role-source.registry';
import { CLOCK, type Clock } from '../../shared/domain/clock';
import { APP_CONFIG, type AppConfig } from '../../shared/infrastructure/config';
import { PrismaThrottlerStorage } from '../../shared/infrastructure/prisma-throttler.storage';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service';
import { THROTTLER } from '../../shared/presentation/scoped-throttler.guard';
import { AccountByPhoneResolver } from './application/account-by-phone.resolver';
import { AccountProfiles } from './application/account-profiles';
import { AccountStatusService } from './application/account-status.service';
import { ACCOUNT_REPOSITORY } from './application/account.repository.port';
import { AdminIssueInviteUseCase } from './application/admin-issue-invite.use-case';
import { AdminRoleSource } from './application/admin-role.source';
import { ChangePasswordUseCase } from './application/change-password.use-case';
import { CreateAdminUseCase } from './application/create-admin.use-case';
import { FindAccountByPhoneUseCase } from './application/find-account-by-phone.use-case';
import { GetMeUseCase } from './application/get-me.use-case';
import { IDENTITY_SETTINGS, type IdentitySettings } from './application/identity-settings.port';
import { INVITE_REPOSITORY } from './application/invite.repository.port';
import { IssueInviteService } from './application/issue-invite.service';
import { LoginUseCase } from './application/login.use-case';
import { LogoutUseCase } from './application/logout.use-case';
import { PASSWORD_HASHER } from './application/password-hasher.port';
import { RedeemInviteUseCase } from './application/redeem-invite.use-case';
import { REFRESH_TOKEN_REPOSITORY } from './application/refresh-token.repository.port';
import { RefreshUseCase } from './application/refresh.use-case';
import { TokenIssuer } from './application/token-issuer';
import { UpdateMeUseCase } from './application/update-me.use-case';
import { ACCESS_TOKEN_SERVICE } from './application/token.port';
import { Argon2Hasher } from './infrastructure/argon2-hasher';
import { ACCESS_TOKEN_TTL, JwtTokenService } from './infrastructure/jwt-token.service';
import { PrismaAccountRepository } from './infrastructure/prisma-account.repository';
import { PrismaInviteRepository } from './infrastructure/prisma-invite.repository';
import { PrismaRefreshTokenRepository } from './infrastructure/prisma-refresh-token.repository';
import { AdminAccountsController } from './presentation/admin-accounts.controller';
import { AdminAdminsController } from './presentation/admin-admins.controller';
import { AddAdminUseCase } from './application/admins/add-admin.use-case';
import { ListAdminsUseCase } from './application/admins/list-admins.use-case';
import { ReissueAdminInviteUseCase } from './application/admins/reissue-admin-invite.use-case';
import { RevokeAdminUseCase } from './application/admins/revoke-admin.use-case';
import { AuthController } from './presentation/auth.controller';
import { MeController } from './presentation/me.controller';

@Module({
  imports: [
    JwtModule.registerAsync({
      inject: [APP_CONFIG],
      useFactory: (config: AppConfig) => ({
        secret: config.jwtSecret,
        signOptions: { algorithm: 'HS256', expiresIn: ACCESS_TOKEN_TTL },
        verifyOptions: { algorithms: ['HS256'] },
      }),
    }),
    ThrottlerModule.forRootAsync({
      inject: [APP_CONFIG, PrismaService, CLOCK],
      // Each ScopedThrottlerGuard counts against one entry, in buckets of its own. The counters
      // live in Postgres, so all instances (and serverless invocations) share them.
      useFactory: (config: AppConfig, prisma: PrismaService, clock: Clock) => ({
        throttlers: [
          { name: THROTTLER.auth, ttl: 60_000, limit: config.authThrottleLimit },
          { name: THROTTLER.person, ttl: 60_000, limit: config.authPhoneThrottleLimit },
        ],
        storage: new PrismaThrottlerStorage(prisma, clock),
      }),
    }),
  ],
  controllers: [AuthController, MeController, AdminAccountsController, AdminAdminsController],
  providers: [
    { provide: ACCOUNT_REPOSITORY, useClass: PrismaAccountRepository },
    { provide: INVITE_REPOSITORY, useClass: PrismaInviteRepository },
    { provide: REFRESH_TOKEN_REPOSITORY, useClass: PrismaRefreshTokenRepository },
    { provide: PASSWORD_HASHER, useClass: Argon2Hasher },
    { provide: ACCESS_TOKEN_SERVICE, useClass: JwtTokenService },
    { provide: ACCESS_TOKEN_VERIFIER, useExisting: ACCESS_TOKEN_SERVICE },
    {
      provide: IDENTITY_SETTINGS,
      inject: [APP_CONFIG],
      useFactory: (config: AppConfig): IdentitySettings => ({
        invitePepper: config.invitePepper,
      }),
    },
    TokenIssuer,
    IssueInviteService,
    AccountByPhoneResolver,
    AccountProfiles,
    AccountStatusService,
    RedeemInviteUseCase,
    LoginUseCase,
    RefreshUseCase,
    LogoutUseCase,
    GetMeUseCase,
    UpdateMeUseCase,
    ChangePasswordUseCase,
    CreateAdminUseCase,
    FindAccountByPhoneUseCase,
    AdminIssueInviteUseCase,
    ListAdminsUseCase,
    AddAdminUseCase,
    ReissueAdminInviteUseCase,
    RevokeAdminUseCase,
    AdminRoleSource,
  ],
  exports: [
    ACCOUNT_REPOSITORY,
    INVITE_REPOSITORY,
    PASSWORD_HASHER,
    ACCESS_TOKEN_VERIFIER,
    IssueInviteService,
    AccountByPhoneResolver,
    AccountProfiles,
    AccountStatusService,
  ],
})
export class IdentityModule implements OnModuleInit {
  constructor(
    private readonly roleSources: RoleSourceRegistry,
    private readonly adminRoles: AdminRoleSource,
  ) {}

  onModuleInit(): void {
    this.roleSources.register(this.adminRoles);
  }
}
