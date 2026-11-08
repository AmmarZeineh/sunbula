import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { TransferCodeRepository } from '../application/transfer-code.repository.port';
import { TransferCode } from '../domain/transfer-code';

@Injectable()
export class PrismaTransferCodeRepository implements TransferCodeRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findByCodeHash(codeHash: string): Promise<TransferCode | null> {
    const row = await this.txHost.tx.transferCode.findUnique({ where: { codeHash } });
    return row ? TransferCode.restore(row) : null;
  }

  async revokeOpenForStudent(studentId: string, by: string, at: Date): Promise<void> {
    await this.txHost.tx.transferCode.updateMany({
      where: { studentId, usedAt: null, revokedAt: null },
      data: { revokedAt: at, revokedBy: by },
    });
  }

  async save(code: TransferCode): Promise<void> {
    const { id, ...data } = code.toProps();
    await this.txHost.tx.transferCode.upsert({
      where: { id },
      create: { id, ...data },
      update: { usedAt: data.usedAt, revokedAt: data.revokedAt, revokedBy: data.revokedBy },
    });
  }
}
