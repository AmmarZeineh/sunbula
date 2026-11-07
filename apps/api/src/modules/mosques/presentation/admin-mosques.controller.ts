import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Put,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { IssuedInviteDto } from '../../../shared/presentation/invite.dto';
import { AccountProfiles } from '../../identity';
import { CreateMosqueUseCase } from '../application/create-mosque.use-case';
import { DeactivateMosqueUseCase } from '../application/deactivate-mosque.use-case';
import { IssueManagerInviteUseCase } from '../application/issue-manager-invite.use-case';
import { ListMosquesUseCase } from '../application/list-mosques.use-case';
import { ReactivateMosqueUseCase } from '../application/reactivate-mosque.use-case';
import { RenameMosqueUseCase } from '../application/rename-mosque.use-case';
import type { MosqueWithInvite } from '../application/mosque-with-invite';
import { ReplaceManagerUseCase } from '../application/replace-manager.use-case';
import type { Mosque } from '../domain/mosque';
import {
  AssignManagerDto,
  CreateMosqueDto,
  MosqueDto,
  MosqueIdParamsDto,
  MosqueWithInviteDto,
  RenameMosqueDto,
} from './admin-mosques.dto';
import { presentInvite, presentMosque, presentMosqueWithInvite } from './mosque.presenter';

/**
 * Platform admin: mosques and their managers. Every use case asserts the admin rule; responses
 * show each manager's phone and name, looked up after the use case has committed.
 */
@ApiTags('admin-mosques')
@ApiBearerAuth('bearer')
@Controller('admin/mosques')
export class AdminMosquesController {
  constructor(
    private readonly createMosque: CreateMosqueUseCase,
    private readonly listMosques: ListMosquesUseCase,
    private readonly renameMosque: RenameMosqueUseCase,
    private readonly deactivateMosque: DeactivateMosqueUseCase,
    private readonly reactivateMosque: ReactivateMosqueUseCase,
    private readonly replaceManager: ReplaceManagerUseCase,
    private readonly issueManagerInvite: IssueManagerInviteUseCase,
    private readonly accounts: AccountProfiles,
  ) {}

  @Post()
  @ApiResponseBody(HttpStatus.CREATED, MosqueWithInviteDto)
  async create(
    @CurrentActor() actor: Actor,
    @Body() body: CreateMosqueDto,
  ): Promise<MosqueWithInviteDto> {
    return this.presentWithInvite(await this.createMosque.execute(actor, body));
  }

  @Get()
  @ApiResponseBody(HttpStatus.OK, [MosqueDto])
  async list(@CurrentActor() actor: Actor): Promise<MosqueDto[]> {
    const mosques = await this.listMosques.execute(actor);
    const withManagers = await this.accounts.attach(mosques, (m) => m.managerAccountId);
    return withManagers.map(([mosque, manager]) => presentMosque(mosque, manager));
  }

  @Patch(':id')
  @ApiResponseBody(HttpStatus.OK, MosqueDto)
  async rename(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
    @Body() body: RenameMosqueDto,
  ): Promise<MosqueDto> {
    return this.present(await this.renameMosque.execute(actor, params.id, body.name));
  }

  @Post(':id/deactivate')
  @ApiResponseBody(HttpStatus.OK, MosqueDto)
  @HttpCode(HttpStatus.OK)
  async deactivate(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<MosqueDto> {
    return this.present(await this.deactivateMosque.execute(actor, params.id));
  }

  @Post(':id/reactivate')
  @ApiResponseBody(HttpStatus.OK, MosqueDto)
  @HttpCode(HttpStatus.OK)
  async reactivate(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<MosqueDto> {
    return this.present(await this.reactivateMosque.execute(actor, params.id));
  }

  @Put(':id/manager')
  @ApiResponseBody(HttpStatus.OK, MosqueWithInviteDto)
  async assignManager(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
    @Body() body: AssignManagerDto,
  ): Promise<MosqueWithInviteDto> {
    return this.presentWithInvite(await this.replaceManager.execute(actor, params.id, body));
  }

  @Post(':id/manager/invite')
  @ApiResponseBody(HttpStatus.CREATED, IssuedInviteDto)
  async inviteManager(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<IssuedInviteDto> {
    return presentInvite(await this.issueManagerInvite.execute(actor, params.id));
  }

  private async present(mosque: Mosque): Promise<MosqueDto> {
    return presentMosque(mosque, await this.accounts.byId(mosque.managerAccountId));
  }

  private async presentWithInvite(result: MosqueWithInvite): Promise<MosqueWithInviteDto> {
    const manager = await this.accounts.byId(result.mosque.managerAccountId);
    return presentMosqueWithInvite(result, manager);
  }
}
