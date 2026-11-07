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
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { CreateMosqueUseCase } from '../application/create-mosque.use-case';
import { DeactivateMosqueUseCase } from '../application/deactivate-mosque.use-case';
import { IssueManagerInviteUseCase } from '../application/issue-manager-invite.use-case';
import { ListMosquesUseCase } from '../application/list-mosques.use-case';
import { ReactivateMosqueUseCase } from '../application/reactivate-mosque.use-case';
import { RenameMosqueUseCase } from '../application/rename-mosque.use-case';
import { ReplaceManagerUseCase } from '../application/replace-manager.use-case';
import {
  AssignManagerDto,
  CreateMosqueDto,
  type IssuedInviteDto,
  type MosqueDto,
  MosqueIdParamsDto,
  type MosqueWithInviteDto,
  RenameMosqueDto,
} from './admin-mosques.dto';
import { presentInvite, presentMosque, presentMosqueWithInvite } from './mosque.presenter';

/** Platform admin: mosques and their managers. Every use case asserts the admin rule. */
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
  ) {}

  @Post()
  async create(
    @CurrentActor() actor: Actor,
    @Body() body: CreateMosqueDto,
  ): Promise<MosqueWithInviteDto> {
    return presentMosqueWithInvite(await this.createMosque.execute(actor, body));
  }

  @Get()
  async list(@CurrentActor() actor: Actor): Promise<MosqueDto[]> {
    return (await this.listMosques.execute(actor)).map(presentMosque);
  }

  @Patch(':id')
  async rename(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
    @Body() body: RenameMosqueDto,
  ): Promise<MosqueDto> {
    return presentMosque(await this.renameMosque.execute(actor, params.id, body.name));
  }

  @Post(':id/deactivate')
  @HttpCode(HttpStatus.OK)
  async deactivate(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<MosqueDto> {
    return presentMosque(await this.deactivateMosque.execute(actor, params.id));
  }

  @Post(':id/reactivate')
  @HttpCode(HttpStatus.OK)
  async reactivate(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<MosqueDto> {
    return presentMosque(await this.reactivateMosque.execute(actor, params.id));
  }

  @Put(':id/manager')
  async assignManager(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
    @Body() body: AssignManagerDto,
  ): Promise<MosqueWithInviteDto> {
    return presentMosqueWithInvite(
      await this.replaceManager.execute(actor, params.id, body.managerPhone),
    );
  }

  @Post(':id/manager/invite')
  async inviteManager(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueIdParamsDto,
  ): Promise<IssuedInviteDto> {
    return presentInvite(await this.issueManagerInvite.execute(actor, params.id));
  }
}
