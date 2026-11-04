import { Module } from '@nestjs/common';
import { ACCOUNT_REPOSITORY } from './application/account.repository.port';
import { INVITE_REPOSITORY } from './application/invite.repository.port';
import { PASSWORD_HASHER } from './application/password-hasher.port';
import { Argon2Hasher } from './infrastructure/argon2-hasher';
import { PrismaAccountRepository } from './infrastructure/prisma-account.repository';
import { PrismaInviteRepository } from './infrastructure/prisma-invite.repository';

@Module({
  providers: [
    { provide: ACCOUNT_REPOSITORY, useClass: PrismaAccountRepository },
    { provide: INVITE_REPOSITORY, useClass: PrismaInviteRepository },
    { provide: PASSWORD_HASHER, useClass: Argon2Hasher },
  ],
  exports: [ACCOUNT_REPOSITORY, INVITE_REPOSITORY, PASSWORD_HASHER],
})
export class IdentityModule {}
