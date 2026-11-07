import { Module } from '@nestjs/common';
import { StudentsModule } from '../students';
import { ListPaperHistoryUseCase } from './application/list-paper-history.use-case';
import { PAPER_HISTORY_REPOSITORY } from './application/paper-history.repository.port';
import { PaperHistoryReader } from './application/paper-history.reader';
import { RecordPaperHistoryUseCase } from './application/record-paper-history.use-case';
import { RevokePaperHistoryEntryUseCase } from './application/revoke-paper-history-entry.use-case';
import { PrismaPaperHistoryRepository } from './infrastructure/prisma-paper-history.repository';
import { PaperHistoryController } from './presentation/paper-history.controller';

@Module({
  imports: [StudentsModule],
  controllers: [PaperHistoryController],
  providers: [
    { provide: PAPER_HISTORY_REPOSITORY, useClass: PrismaPaperHistoryRepository },
    RecordPaperHistoryUseCase,
    ListPaperHistoryUseCase,
    RevokePaperHistoryEntryUseCase,
    PaperHistoryReader,
  ],
  exports: [PaperHistoryReader],
})
export class PaperHistoryModule {}
