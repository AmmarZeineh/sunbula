import { Controller, Get, HttpStatus, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import { AdminIssueInviteUseCase } from '../application/admin-issue-invite.use-case';
import { FindAccountByPhoneUseCase } from '../application/find-account-by-phone.use-case';
import { AccountIdParamsDto, AccountLookupQueryDto, AdminAccountDto } from './admin-accounts.dto';

/**
 * Platform admin: finds an account by phone and issues it an invite when nobody else can (an
 * expired or locked invite withheld by every mosque) or its owner lost access. Every use case
 * asserts the admin rule.
 */
@ApiTags('admin-accounts')
@ApiBearerAuth('bearer')
@Controller('admin/accounts')
export class AdminAccountsController {
  constructor(
    private readonly findAccount: FindAccountByPhoneUseCase,
    private readonly issueInvite: AdminIssueInviteUseCase,
  ) {}

  @Get()
  @ApiResponseBody(HttpStatus.OK, AdminAccountDto)
  find(
    @CurrentActor() actor: Actor,
    @Query() query: AccountLookupQueryDto,
  ): Promise<AdminAccountDto> {
    return this.findAccount.execute(actor, query.phone);
  }

  @Post(':accountId/invite')
  @ApiResponseBody(HttpStatus.CREATED, IssuedInviteDto)
  async invite(
    @CurrentActor() actor: Actor,
    @Param() params: AccountIdParamsDto,
  ): Promise<IssuedInviteDto> {
    const invite = await this.issueInvite.execute(actor, params.accountId);
    return {
      code: invite.code,
      expiresAt: invite.expiresAt.toISOString(),
      whatsappUrl: invite.whatsappUrl,
      message: invite.message,
    };
  }
}
