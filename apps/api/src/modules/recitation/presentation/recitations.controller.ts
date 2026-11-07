import { Body, Controller, Get, Param, Post, Put, Query, Res } from '@nestjs/common';
import type { Response } from 'express';
import type { Actor } from '../../../shared/application/actor';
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
  type RecitationDto,
  type RecitationPageDto,
  RecitationParamsDto,
  RecitationStudentParamsDto,
  SubmitRecitationDto,
} from './recitations.dto';

/** Recitations of students. Every use case asserts its own access rule. */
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
    });
    setIdempotentStatus(response, created);
    return presentRecitation(view);
  }

  @Get('students/:id/recitations')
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
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: RecitationParamsDto,
  ): Promise<RecitationDto> {
    return presentRecitation(await this.getRecitation.execute(actor, params.id));
  }

  @Put('recitations/:id')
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
