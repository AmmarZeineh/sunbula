import { Controller, Get, Param } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { GetProgressUseCase } from '../application/get-progress.use-case';
import { ProgressStudentParamsDto, StudentProgressDto } from './progress.dto';

/** Memorization progress of students. The use case asserts its own access rule. */
@ApiTags('progress')
@ApiBearerAuth('bearer')
@Controller()
export class ProgressController {
  constructor(private readonly getProgress: GetProgressUseCase) {}

  @Get('students/:id/progress')
  @ApiOkResponse({ type: StudentProgressDto.Output })
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: ProgressStudentParamsDto,
  ): Promise<StudentProgressDto> {
    return this.getProgress.execute(actor, params.id);
  }
}
