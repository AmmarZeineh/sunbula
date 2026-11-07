import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { PaperHistoryEntry as PaperHistoryEntryRow } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type { PaperHistoryRepository } from '../application/paper-history.repository.port';
import { PaperHistoryEntry } from '../domain/paper-history-entry';

// UUIDv7 ids sort by creation time; enteredAt first keeps the order explicit.
const OLDEST_FIRST = [{ enteredAt: 'asc' as const }, { id: 'asc' as const }];

function toDomain(row: PaperHistoryEntryRow): PaperHistoryEntry {
  return PaperHistoryEntry.restore(row);
}

@Injectable()
export class PrismaPaperHistoryRepository implements PaperHistoryRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<PaperHistoryEntry | null> {
    // A malformed id cannot name an entry; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    const row = await this.txHost.tx.paperHistoryEntry.findUnique({ where: { id } });
    return row ? toDomain(row) : null;
  }

  async listByStudent(studentId: string): Promise<PaperHistoryEntry[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.paperHistoryEntry.findMany({
      where: { studentId },
      orderBy: OLDEST_FIRST,
    });
    return rows.map(toDomain);
  }

  async listActiveByStudent(studentId: string): Promise<PaperHistoryEntry[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.paperHistoryEntry.findMany({
      where: { studentId, revokedAt: null },
      orderBy: OLDEST_FIRST,
    });
    return rows.map(toDomain);
  }

  async save(entry: PaperHistoryEntry): Promise<void> {
    const { id, ...data } = entry.toProps();
    await this.txHost.tx.paperHistoryEntry.upsert({
      where: { id },
      create: { id, ...data },
      update: { revokedAt: data.revokedAt, revokedBy: data.revokedBy },
    });
  }
}
