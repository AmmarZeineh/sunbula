import { Global, Module } from '@nestjs/common';
import { REVISION_REPOSITORY } from '../application/revision.repository.port';
import { PrismaRevisionRepository } from './prisma-revision.repository';

/** The change history of records: attendance and recitation edits, student reactivations. */
@Global()
@Module({
  providers: [{ provide: REVISION_REPOSITORY, useClass: PrismaRevisionRepository }],
  exports: [REVISION_REPOSITORY],
})
export class RevisionsModule {}
