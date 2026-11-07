import { Global, Module } from '@nestjs/common';
import { REVISION_REPOSITORY } from '../application/revision.repository.port';
import { PrismaRevisionRepository } from './prisma-revision.repository';

/** The correction history of records, written by attendance and recitation edits. */
@Global()
@Module({
  providers: [{ provide: REVISION_REPOSITORY, useClass: PrismaRevisionRepository }],
  exports: [REVISION_REPOSITORY],
})
export class RevisionsModule {}
