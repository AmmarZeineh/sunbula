import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { RevisionRepository } from '../application/revision.repository.port';
import type { Revision } from '../domain/revision';

@Injectable()
export class PrismaRevisionRepository implements RevisionRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async add(revision: Revision): Promise<void> {
    await this.txHost.tx.revision.create({ data: { ...revision } });
  }
}
