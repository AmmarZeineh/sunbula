import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { MosqueOverviewQuery } from '../application/mosque-overview.query';
import { NeedsAttentionQuery } from '../application/needs-attention.query';
import {
  DashboardMosqueParamsDto,
  MosqueOverviewDto,
  MosqueOverviewQueryDto,
  NeedsAttentionDto,
} from './dashboard.dto';

/** The mosque manager's dashboard. Each query asserts its own access rule. */
@ApiTags('dashboard')
@ApiBearerAuth('bearer')
@Controller()
export class DashboardController {
  constructor(
    private readonly mosqueOverview: MosqueOverviewQuery,
    private readonly needsAttention: NeedsAttentionQuery,
  ) {}

  @Get('mosques/:id/overview')
  @ApiOkResponse({ type: MosqueOverviewDto.Output })
  async overview(
    @CurrentActor() actor: Actor,
    @Param() params: DashboardMosqueParamsDto,
    @Query() query: MosqueOverviewQueryDto,
  ): Promise<MosqueOverviewDto> {
    return this.mosqueOverview.execute(actor, params.id, query.month);
  }

  @Get('mosques/:id/attention')
  @ApiOkResponse({ type: NeedsAttentionDto.Output })
  async attention(
    @CurrentActor() actor: Actor,
    @Param() params: DashboardMosqueParamsDto,
  ): Promise<NeedsAttentionDto> {
    const result = await this.needsAttention.execute(actor, params.id);
    return {
      ...result,
      studentsWithoutRecitation: result.studentsWithoutRecitation.map((student) => ({
        ...student,
        lastRecitationAt: student.lastRecitationAt?.toISOString() ?? null,
      })),
    };
  }
}
