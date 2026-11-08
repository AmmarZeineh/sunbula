import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type { SessionRepository } from '../application/session.repository.port';
import { Session } from '../domain/session';

@Injectable()
export class PrismaSessionRepository implements SessionRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<Session | null> {
    // A malformed id cannot name a session; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    const row = await this.txHost.tx.session.findUnique({ where: { id } });
    return row ? Session.restore(row) : null;
  }

  async findByIdForUpdate(id: string): Promise<Session | null> {
    if (!isUuid(id)) return null;
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Session" WHERE "id" = ${id}::uuid FOR UPDATE`;
    return locked.length > 0 ? this.findById(id) : null;
  }

  async findByCircleAndDate(circleId: string, date: string): Promise<Session | null> {
    if (!isUuid(circleId)) return null;
    const row = await this.txHost.tx.session.findUnique({
      where: { circleId_date: { circleId, date } },
    });
    return row ? Session.restore(row) : null;
  }

  async listByCircleBetween(circleId: string, from: string, to: string): Promise<Session[]> {
    if (!isUuid(circleId)) return [];
    // YYYY-MM-DD strings sort like the dates they name.
    const rows = await this.txHost.tx.session.findMany({
      where: { circleId, date: { gte: from, lte: to } },
      orderBy: { date: 'asc' },
    });
    return rows.map((row) => Session.restore(row));
  }

  async save(session: Session): Promise<void> {
    await this.txHost.tx.session.create({ data: session.toProps() });
  }
}
