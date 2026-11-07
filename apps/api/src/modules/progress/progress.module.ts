import { Module } from '@nestjs/common';
import { PaperHistoryModule } from '../paper-history';
import { RecitationModule } from '../recitation';
import { GetProgressUseCase } from './application/get-progress.use-case';
import { ProgressController } from './presentation/progress.controller';

/** The mushaf and the access policy come from global modules. */
@Module({
  imports: [RecitationModule, PaperHistoryModule],
  controllers: [ProgressController],
  providers: [GetProgressUseCase],
})
export class ProgressModule {}
