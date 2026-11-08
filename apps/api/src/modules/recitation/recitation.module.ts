import { Module } from '@nestjs/common';
import { AttendanceModule } from '../attendance';
import { CirclesModule } from '../circles';
import { StudentsModule } from '../students';
import { CorrectRecitationUseCase } from './application/correct-recitation.use-case';
import { GetRecitationUseCase } from './application/get-recitation.use-case';
import { ListRecitationsUseCase } from './application/list-recitations.use-case';
import { PLACEMENT_HISTORY } from './application/placement-history.port';
import { RECITATION_REPOSITORY } from './application/recitation.repository.port';
import { RecitationReader } from './application/recitation.reader';
import { SESSION_CIRCLE_LOOKUP } from './application/session-circle-lookup.port';
import { SubmitRecitationUseCase } from './application/submit-recitation.use-case';
import { PrismaPlacementHistory } from './infrastructure/prisma-placement-history';
import { PrismaRecitationRepository } from './infrastructure/prisma-recitation.repository';
import { PrismaSessionCircleLookup } from './infrastructure/prisma-session-circle-lookup';
import { RecitationsController } from './presentation/recitations.controller';

/**
 * Revisions, the notification outbox and the mushaf come from global modules; circles and
 * attendance lock the circle and open the session a late recitation names by date.
 */
@Module({
  imports: [StudentsModule, CirclesModule, AttendanceModule],
  controllers: [RecitationsController],
  providers: [
    { provide: RECITATION_REPOSITORY, useClass: PrismaRecitationRepository },
    { provide: SESSION_CIRCLE_LOOKUP, useClass: PrismaSessionCircleLookup },
    { provide: PLACEMENT_HISTORY, useClass: PrismaPlacementHistory },
    SubmitRecitationUseCase,
    CorrectRecitationUseCase,
    GetRecitationUseCase,
    ListRecitationsUseCase,
    RecitationReader,
  ],
  exports: [RecitationReader],
})
export class RecitationModule {}
