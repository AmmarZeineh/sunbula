import { Module } from '@nestjs/common';
import { StudentsModule } from '../students';
import { CorrectRecitationUseCase } from './application/correct-recitation.use-case';
import { GetRecitationUseCase } from './application/get-recitation.use-case';
import { ListRecitationsUseCase } from './application/list-recitations.use-case';
import { RECITATION_REPOSITORY } from './application/recitation.repository.port';
import { RecitationReader } from './application/recitation.reader';
import { SESSION_CIRCLE_LOOKUP } from './application/session-circle-lookup.port';
import { SubmitRecitationUseCase } from './application/submit-recitation.use-case';
import { PrismaRecitationRepository } from './infrastructure/prisma-recitation.repository';
import { PrismaSessionCircleLookup } from './infrastructure/prisma-session-circle-lookup';
import { RecitationsController } from './presentation/recitations.controller';

/** Revisions, the notification outbox and the mushaf come from global modules. */
@Module({
  imports: [StudentsModule],
  controllers: [RecitationsController],
  providers: [
    { provide: RECITATION_REPOSITORY, useClass: PrismaRecitationRepository },
    { provide: SESSION_CIRCLE_LOOKUP, useClass: PrismaSessionCircleLookup },
    SubmitRecitationUseCase,
    CorrectRecitationUseCase,
    GetRecitationUseCase,
    ListRecitationsUseCase,
    RecitationReader,
  ],
  exports: [RecitationReader],
})
export class RecitationModule {}
