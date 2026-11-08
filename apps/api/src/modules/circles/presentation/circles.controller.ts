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
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ApiReissuedInviteResponse } from '../../../shared/presentation/invite.dto';
import { ArchiveCircleUseCase } from '../application/archive-circle.use-case';
import { AssignTeacherUseCase } from '../application/assign-teacher.use-case';
import { CreateCircleUseCase } from '../application/create-circle.use-case';
import { IssueTeacherInviteUseCase } from '../application/issue-teacher-invite.use-case';
import { ListCirclesUseCase } from '../application/list-circles.use-case';
import { UpdateCircleUseCase } from '../application/update-circle.use-case';
import {
  AssignTeacherDto,
  CircleDto,
  CircleIdParamsDto,
  CircleWithInviteDto,
  CreateCircleDto,
  ListCirclesQueryDto,
  MosqueCirclesParamsDto,
  type ReissuedTeacherInviteDto,
  UpdateCircleDto,
} from './circles.dto';
import { presentCircle, presentCircleWithInvite, presentReissuedInvite } from './circle.presenter';

/**
 * Mosque manager: circles, their schedules and teachers. Every use case asserts the manager rule
 * and returns each teacher's phone and name, read inside its own transaction.
 */
@ApiTags('circles')
@ApiBearerAuth('bearer')
@Controller()
export class CirclesController {
  constructor(
    private readonly createCircle: CreateCircleUseCase,
    private readonly listCircles: ListCirclesUseCase,
    private readonly updateCircle: UpdateCircleUseCase,
    private readonly assignTeacher: AssignTeacherUseCase,
    private readonly archiveCircle: ArchiveCircleUseCase,
    private readonly issueTeacherInvite: IssueTeacherInviteUseCase,
  ) {}

  @Post('mosques/:mosqueId/circles')
  @ApiResponseBody(HttpStatus.CREATED, CircleWithInviteDto)
  async create(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueCirclesParamsDto,
    @Body() body: CreateCircleDto,
  ): Promise<CircleWithInviteDto> {
    return presentCircleWithInvite(await this.createCircle.execute(actor, params.mosqueId, body));
  }

  @Get('mosques/:mosqueId/circles')
  @ApiResponseBody(HttpStatus.OK, [CircleDto])
  async list(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueCirclesParamsDto,
    @Query() query: ListCirclesQueryDto,
  ): Promise<CircleDto[]> {
    const circles = await this.listCircles.execute(actor, params.mosqueId, query.includeArchived);
    return circles.map(presentCircle);
  }

  @Patch('circles/:id')
  @ApiResponseBody(HttpStatus.OK, CircleDto)
  async update(
    @CurrentActor() actor: Actor,
    @Param() params: CircleIdParamsDto,
    @Body() body: UpdateCircleDto,
  ): Promise<CircleDto> {
    return presentCircle(await this.updateCircle.execute(actor, params.id, body));
  }

  @Put('circles/:id/teacher')
  @ApiResponseBody(HttpStatus.OK, CircleWithInviteDto)
  async replaceTeacher(
    @CurrentActor() actor: Actor,
    @Param() params: CircleIdParamsDto,
    @Body() body: AssignTeacherDto,
  ): Promise<CircleWithInviteDto> {
    return presentCircleWithInvite(await this.assignTeacher.execute(actor, params.id, body));
  }

  @Post('circles/:id/archive')
  @ApiResponseBody(HttpStatus.OK, CircleDto)
  @HttpCode(HttpStatus.OK)
  async archive(
    @CurrentActor() actor: Actor,
    @Param() params: CircleIdParamsDto,
  ): Promise<CircleDto> {
    return presentCircle(await this.archiveCircle.execute(actor, params.id));
  }

  @Post('circles/:id/teacher/invite')
  @ApiReissuedInviteResponse()
  async inviteTeacher(
    @CurrentActor() actor: Actor,
    @Param() params: CircleIdParamsDto,
  ): Promise<ReissuedTeacherInviteDto> {
    return presentReissuedInvite(await this.issueTeacherInvite.execute(actor, params.id));
  }
}
