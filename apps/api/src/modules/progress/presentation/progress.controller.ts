import { Controller, Get, Param } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { GetProgressUseCase } from '../application/get-progress.use-case';
import { ProgressStudentParamsDto, type StudentProgressDto } from './progress.dto';

/** Memorization progress of students. The use case asserts its own access rule. */
@Controller()
export class ProgressController {
  constructor(private readonly getProgress: GetProgressUseCase) {}

  @Get('students/:id/progress')
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: ProgressStudentParamsDto,
  ): Promise<StudentProgressDto> {
    return this.getProgress.execute(actor, params.id);
  }
}
