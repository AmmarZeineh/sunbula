import { Body, Controller, Get, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ListPaperHistoryUseCase } from '../application/list-paper-history.use-case';
import { RecordPaperHistoryUseCase } from '../application/record-paper-history.use-case';
import { RevokePaperHistoryEntryUseCase } from '../application/revoke-paper-history-entry.use-case';
import {
  CreatePaperHistoryDto,
  CreatePaperHistoryResponseDto,
  PaperHistoryEntryDto,
  PaperHistoryEntryParamsDto,
  PaperHistoryStudentParamsDto,
} from './paper-history.dto';
import { presentPaperHistoryEntry } from './paper-history.presenter';

/** Memorization a student did before the app. Every use case asserts its own access rule. */
@ApiTags('paper-history')
@ApiBearerAuth('bearer')
@Controller()
export class PaperHistoryController {
  constructor(
    private readonly recordPaperHistory: RecordPaperHistoryUseCase,
    private readonly listPaperHistory: ListPaperHistoryUseCase,
    private readonly revokeEntry: RevokePaperHistoryEntryUseCase,
  ) {}

  @Post('students/:id/paper-history')
  @ApiResponseBody(HttpStatus.CREATED, CreatePaperHistoryResponseDto)
  async create(
    @CurrentActor() actor: Actor,
    @Param() params: PaperHistoryStudentParamsDto,
    @Body() body: CreatePaperHistoryDto,
  ): Promise<CreatePaperHistoryResponseDto> {
    const entries = await this.recordPaperHistory.execute(actor, params.id, body.entries);
    return { entries: entries.map(presentPaperHistoryEntry) };
  }

  @Get('students/:id/paper-history')
  @ApiResponseBody(HttpStatus.OK, [PaperHistoryEntryDto])
  async list(
    @CurrentActor() actor: Actor,
    @Param() params: PaperHistoryStudentParamsDto,
  ): Promise<PaperHistoryEntryDto[]> {
    return (await this.listPaperHistory.execute(actor, params.id)).map(presentPaperHistoryEntry);
  }

  @Post('paper-history/:entryId/revoke')
  @ApiResponseBody(HttpStatus.OK, PaperHistoryEntryDto)
  @HttpCode(HttpStatus.OK)
  async revoke(
    @CurrentActor() actor: Actor,
    @Param() params: PaperHistoryEntryParamsDto,
  ): Promise<PaperHistoryEntryDto> {
    return presentPaperHistoryEntry(await this.revokeEntry.execute(actor, params.entryId));
  }
}
