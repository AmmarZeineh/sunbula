import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { Prisma } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import {
  type StudentCreationKey,
  type StudentCreationKeyRepository,
  StudentCreationKeyTakenError,
} from '../application/student-creation-key.repository.port';

/** A unique violation of the StudentCreationKey primary key (Prisma P2002). */
function isKeyConflict(error: unknown): boolean {
  if (!(error instanceof Prisma.PrismaClientKnownRequestError) || error.code !== 'P2002') {
    return false;
  }
  const target = error.meta?.['target'];
  return Array.isArray(target)
    ? target.includes('idempotencyKey')
    : String(target).includes('idempotencyKey');
}

@Injectable()
export class PrismaStudentCreationKeyRepository implements StudentCreationKeyRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async find(idempotencyKey: string): Promise<StudentCreationKey | null> {
    if (!isUuid(idempotencyKey)) return null;
    return this.txHost.tx.studentCreationKey.findUnique({ where: { idempotencyKey } });
  }

  async insert(key: StudentCreationKey): Promise<void> {
    try {
      await this.txHost.tx.studentCreationKey.create({ data: key });
    } catch (error) {
      if (isKeyConflict(error)) throw new StudentCreationKeyTakenError(key.idempotencyKey);
      throw error;
    }
  }
}
