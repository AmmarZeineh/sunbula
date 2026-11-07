import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { Prisma } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import { newId } from '../../../shared/domain/ids';
import type { AyahRange } from '../../quran';
import {
  IdempotencyKeyTakenError,
  type RecitationPosition,
  type RecordMosqueFilter,
  type RecitationRepository,
} from '../application/recitation.repository.port';
import type { Mistake } from '../domain/mistake';
import { Recitation, type RecitationProps } from '../domain/recitation';

const WITH_MISTAKES = {
  mistakes: {
    orderBy: [{ surah: 'asc' as const }, { ayah: 'asc' as const }, { word: 'asc' as const }],
  },
} satisfies Prisma.RecitationInclude;

type RecitationRow = Prisma.RecitationGetPayload<{ include: typeof WITH_MISTAKES }>;

// UUIDv7 ids sort by creation time; recordedAt first keeps the order explicit.
const NEWEST_FIRST = [{ recordedAt: 'desc' as const }, { id: 'desc' as const }];

function rangeOf(row: {
  fromSurah: number;
  fromAyah: number;
  toSurah: number;
  toAyah: number;
}): AyahRange {
  return {
    from: { surah: row.fromSurah, ayah: row.fromAyah },
    to: { surah: row.toSurah, ayah: row.toAyah },
  };
}

function toDomain(row: RecitationRow): Recitation {
  const { mistakes, fromSurah, fromAyah, toSurah, toAyah, ...rest } = row;
  return Recitation.restore({
    ...rest,
    range: rangeOf({ fromSurah, fromAyah, toSurah, toAyah }),
    mistakes: mistakes.map(({ surah, ayah, word, type }) => ({ surah, ayah, word, type })),
  });
}

/** The columns a correction rewrites. */
function contentColumns(props: RecitationProps) {
  return {
    fromSurah: props.range.from.surah,
    fromAyah: props.range.from.ayah,
    toSurah: props.range.to.surah,
    toAyah: props.range.to.ayah,
    fromGlobal: props.fromGlobal,
    toGlobal: props.toGlobal,
    grade: props.grade,
    note: props.note,
    updatedAt: props.updatedAt,
  };
}

function mistakeRows(mistakes: readonly Mistake[]) {
  return mistakes.map((mistake) => ({ id: newId(), ...mistake }));
}

/** A unique violation of Recitation.idempotencyKey (Prisma P2002). */
function isIdempotencyKeyConflict(error: unknown): boolean {
  if (!(error instanceof Prisma.PrismaClientKnownRequestError) || error.code !== 'P2002') {
    return false;
  }
  const target = error.meta?.['target'];
  return Array.isArray(target)
    ? target.includes('idempotencyKey')
    : String(target).includes('idempotencyKey');
}

@Injectable()
export class PrismaRecitationRepository implements RecitationRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<Recitation | null> {
    // A malformed id cannot name a recitation; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    const row = await this.txHost.tx.recitation.findUnique({
      where: { id },
      include: WITH_MISTAKES,
    });
    return row ? toDomain(row) : null;
  }

  async findByIdForUpdate(id: string): Promise<Recitation | null> {
    if (!isUuid(id)) return null;
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Recitation" WHERE "id" = ${id}::uuid FOR UPDATE`;
    return locked.length > 0 ? this.findById(id) : null;
  }

  async findByIdempotencyKey(idempotencyKey: string): Promise<Recitation | null> {
    if (!isUuid(idempotencyKey)) return null;
    const row = await this.txHost.tx.recitation.findUnique({
      where: { idempotencyKey },
      include: WITH_MISTAKES,
    });
    return row ? toDomain(row) : null;
  }

  async insert(recitation: Recitation): Promise<void> {
    const props = recitation.toProps();
    try {
      await this.txHost.tx.recitation.create({
        data: {
          id: props.id,
          idempotencyKey: props.idempotencyKey,
          submissionHash: props.submissionHash,
          studentId: props.studentId,
          circleId: props.circleId,
          mosqueId: props.mosqueId,
          sessionId: props.sessionId,
          recordedBy: props.recordedBy,
          recordedAt: props.recordedAt,
          ...contentColumns(props),
          mistakes: { create: mistakeRows(props.mistakes) },
        },
      });
    } catch (error) {
      if (isIdempotencyKeyConflict(error)) {
        throw new IdempotencyKeyTakenError(props.idempotencyKey);
      }
      throw error;
    }
  }

  async update(recitation: Recitation): Promise<void> {
    const props = recitation.toProps();
    const tx = this.txHost.tx;
    await tx.recitation.update({ where: { id: props.id }, data: contentColumns(props) });
    // The mistakes are part of the recitation's content: replaced as a whole, while the
    // Revision written with the correction keeps the previous ones.
    await tx.mistake.deleteMany({ where: { recitationId: props.id } });
    await tx.mistake.createMany({
      data: mistakeRows(props.mistakes).map((row) => ({ ...row, recitationId: props.id })),
    });
  }

  async mosqueIdsOfStudent(studentId: string): Promise<string[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.recitation.findMany({
      where: { studentId },
      distinct: ['mosqueId'],
      select: { mosqueId: true },
    });
    return rows.map((row) => row.mosqueId);
  }

  async listByStudent(
    studentId: string,
    query: { mosqueIds: readonly string[]; after: RecitationPosition | null; limit: number },
  ): Promise<Recitation[]> {
    const mosqueIds = query.mosqueIds.filter((id) => isUuid(id));
    if (!isUuid(studentId) || mosqueIds.length === 0) return [];
    const { after } = query;
    const rows = await this.txHost.tx.recitation.findMany({
      where: {
        studentId,
        mosqueId: { in: mosqueIds },
        ...(after && {
          OR: [
            { recordedAt: { lt: after.recordedAt } },
            { recordedAt: after.recordedAt, id: { lt: after.id } },
          ],
        }),
      },
      include: WITH_MISTAKES,
      orderBy: NEWEST_FIRST,
      take: query.limit,
    });
    return rows.map(toDomain);
  }

  async passingRanges(studentId: string, filter: RecordMosqueFilter = {}): Promise<AyahRange[]> {
    if (!isUuid(studentId)) return [];
    const rows = await this.txHost.tx.recitation.findMany({
      where: {
        studentId,
        grade: { not: 'REPEAT' },
        ...(filter.mosqueIds !== undefined && { mosqueId: { in: [...filter.mosqueIds] } }),
      },
      select: { fromSurah: true, fromAyah: true, toSurah: true, toAyah: true },
      orderBy: [{ fromGlobal: 'asc' }, { toGlobal: 'asc' }, { id: 'asc' }],
    });
    return rows.map(rangeOf);
  }

  async lastRecordedAt(studentId: string): Promise<Date | null> {
    if (!isUuid(studentId)) return null;
    const result = await this.txHost.tx.recitation.aggregate({
      where: { studentId },
      _max: { recordedAt: true },
    });
    return result._max.recordedAt;
  }
}
