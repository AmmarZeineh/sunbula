import { Body, Controller, Get, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import { AddAdminUseCase } from '../application/admins/add-admin.use-case';
import { ListAdminsUseCase } from '../application/admins/list-admins.use-case';
import { ReissueAdminInviteUseCase } from '../application/admins/reissue-admin-invite.use-case';
import { RevokeAdminUseCase } from '../application/admins/revoke-admin.use-case';
import type { IssuedInvite } from '../application/issue-invite.service';
import { AddAdminDto, AddAdminResponseDto, AdminDto, AdminIdParamsDto } from './admin-admins.dto';

function presentInvite(invite: IssuedInvite): IssuedInviteDto {
  return {
    code: invite.code,
    expiresAt: invite.expiresAt.toISOString(),
    whatsappUrl: invite.whatsappUrl,
    message: invite.message,
  };
}

/** Platform admin: the admins, adding one, a new code for one, removing one (Plan 3). */
@ApiTags('admin-admins')
@ApiBearerAuth('bearer')
@Controller('admin/admins')
export class AdminAdminsController {
  constructor(
    private readonly listAdmins: ListAdminsUseCase,
    private readonly addAdmin: AddAdminUseCase,
    private readonly reissueInvite: ReissueAdminInviteUseCase,
    private readonly revokeAdmin: RevokeAdminUseCase,
  ) {}

  @Get()
  @ApiResponseBody(HttpStatus.OK, [AdminDto])
  list(@CurrentActor() actor: Actor): Promise<AdminDto[]> {
    return this.listAdmins.execute(actor);
  }

  @Post()
  @ApiResponseBody(HttpStatus.CREATED, AddAdminResponseDto)
  async add(@CurrentActor() actor: Actor, @Body() body: AddAdminDto): Promise<AddAdminResponseDto> {
    const { admin, invite } = await this.addAdmin.execute(actor, body);
    return invite ? { admin, invite: presentInvite(invite) } : { admin };
  }

  @Post(':accountId/invite')
  @ApiResponseBody(HttpStatus.CREATED, IssuedInviteDto)
  async invite(
    @CurrentActor() actor: Actor,
    @Param() params: AdminIdParamsDto,
  ): Promise<IssuedInviteDto> {
    return presentInvite(await this.reissueInvite.execute(actor, params.accountId));
  }

  @Post(':accountId/revoke')
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  async revoke(@CurrentActor() actor: Actor, @Param() params: AdminIdParamsDto): Promise<void> {
    await this.revokeAdmin.execute(actor, params.accountId);
  }
}
