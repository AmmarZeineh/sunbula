import { Body, Controller, Get, HttpStatus, Param, Post, Put, Query, Res } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { setIdempotentStatus } from '../../../shared/presentation/idempotency';
import { CorrectRecitationUseCase } from '../application/correct-recitation.use-case';
import { GetRecitationUseCase } from '../application/get-recitation.use-case';
import { ListRecitationsUseCase } from '../application/list-recitations.use-case';
import { SubmitRecitationUseCase } from '../application/submit-recitation.use-case';
import { contentOf, presentRecitation, presentRecitationPage } from './recitation.presenter';
import {
  CorrectRecitationDto,
  ListRecitationsQueryDto,
  RecitationDto,
  RecitationPageDto,
  RecitationParamsDto,
  RecitationStudentParamsDto,
  SubmitRecitationDto,
} from './recitations.dto';

/** Recitations of students. Every use case asserts its own access rule. */
@ApiTags('recitations')
@ApiBearerAuth('bearer')
@Controller()
export class RecitationsController {
  constructor(
    private readonly submitRecitation: SubmitRecitationUseCase,
    private readonly correctRecitation: CorrectRecitationUseCase,
    private readonly getRecitation: GetRecitationUseCase,
    private readonly listRecitations: ListRecitationsUseCase,
  ) {}

  /** 201 when created; 200 with the original when the idempotency key was seen before. */
  @Post('students/:id/recitations')
  @ApiResponseBody(HttpStatus.CREATED, RecitationDto, 'Recorded.')
  @ApiResponseBody(HttpStatus.OK, RecitationDto, 'A retry: the first recitation.')
  async submit(
    @CurrentActor() actor: Actor,
    @Param() params: RecitationStudentParamsDto,
    @Body() body: SubmitRecitationDto,
    @Res({ passthrough: true }) response: Response,
  ): Promise<RecitationDto> {
    const { view, created } = await this.submitRecitation.execute(actor, params.id, {
      ...contentOf(body),
      idempotencyKey: body.idempotencyKey,
      sessionId: body.sessionId ?? null,
      ...(body.sessionDate === undefined ? {} : { sessionDate: body.sessionDate }),
      ...(body.recordedAt === undefined ? {} : { recordedAt: new Date(body.recordedAt) }),
    });
    setIdempotentStatus(response, created);
    return presentRecitation(view);
  }

  @Get('students/:id/recitations')
  @ApiResponseBody(HttpStatus.OK, RecitationPageDto)
  async list(
    @CurrentActor() actor: Actor,
    @Param() params: RecitationStudentParamsDto,
    @Query() query: ListRecitationsQueryDto,
  ): Promise<RecitationPageDto> {
    const page = await this.listRecitations.execute(actor, params.id, {
      ...(query.cursor !== undefined && { cursor: query.cursor }),
      limit: query.limit,
    });
    return presentRecitationPage(page);
  }

  @Get('recitations/:id')
  @ApiResponseBody(HttpStatus.OK, RecitationDto)
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: RecitationParamsDto,
  ): Promise<RecitationDto> {
    return presentRecitation(await this.getRecitation.execute(actor, params.id));
  }

  @Put('recitations/:id')
  @ApiResponseBody(HttpStatus.OK, RecitationDto)
  async correct(
    @CurrentActor() actor: Actor,
    @Param() params: RecitationParamsDto,
    @Body() body: CorrectRecitationDto,
  ): Promise<RecitationDto> {
    return presentRecitation(
      await this.correctRecitation.execute(actor, params.id, contentOf(body)),
    );
  }
}
