import {
  IdempotencyKeyTakenError,
  type RecitationPosition,
  type RecordMosqueFilter,
  type RecitationRepository,
} from '../../src/modules/recitation/application/recitation.repository.port';
import type {
  PastPlacement,
  PlacementHistory,
} from '../../src/modules/recitation/application/placement-history.port';
import type {
  SessionCircleLookup,
  SessionRef,
} from '../../src/modules/recitation/application/session-circle-lookup.port';
import { Recitation, type RecitationProps } from '../../src/modules/recitation/domain/recitation';
import type { AyahRange } from '../../src/modules/quran';
import type { InMemorySessions } from './attendance-fakes';
import type { InMemoryStudents } from './student-fakes';

/** Newest first by (recordedAt, id), like the list query. */
const newestFirst = (a: RecitationProps, b: RecitationProps) =>
  b.recordedAt.getTime() - a.recordedAt.getTime() || b.id.localeCompare(a.id);

const isOlderThan = (row: RecitationProps, after: RecitationPosition) =>
  row.recordedAt.getTime() < after.recordedAt.getTime() ||
  (row.recordedAt.getTime() === after.recordedAt.getTime() && row.id < after.id);

/** In-memory RecitationRepository with the unique index on idempotencyKey. */
export class InMemoryRecitations implements RecitationRepository {
  readonly rows = new Map<string, RecitationProps>();
  /** Records lock requests so tests can check that corrections lock the recitation. */
  readonly lockedIds: string[] = [];
  /**
   * Runs once before the next insert, as if a concurrent transaction committed in between
   * (after this one looked the key up).
   */
  beforeNextInsert: (() => void) | null = null;

  async findById(id: string): Promise<Recitation | null> {
    const row = this.rows.get(id);
    return row ? Recitation.restore(row) : null;
  }
  findByIdForUpdate(id: string): Promise<Recitation | null> {
    this.lockedIds.push(id);
    return this.findById(id);
  }
  async findByIdempotencyKey(idempotencyKey: string): Promise<Recitation | null> {
    const row = [...this.rows.values()].find((r) => r.idempotencyKey === idempotencyKey);
    return row ? Recitation.restore(row) : null;
  }
  async insert(recitation: Recitation): Promise<void> {
    const hook = this.beforeNextInsert;
    this.beforeNextInsert = null;
    hook?.();
    const row = recitation.toProps();
    if ([...this.rows.values()].some((r) => r.idempotencyKey === row.idempotencyKey)) {
      throw new IdempotencyKeyTakenError(row.idempotencyKey);
    }
    this.rows.set(row.id, row);
  }
  async update(recitation: Recitation): Promise<void> {
    const row = recitation.toProps();
    if (!this.rows.has(row.id)) throw new Error(`no recitation ${row.id}`);
    this.rows.set(row.id, row);
  }
  async mosqueIdsOfStudent(studentId: string): Promise<string[]> {
    return [...new Set(this.ofStudent(studentId).map((r) => r.mosqueId))];
  }
  async listByStudent(
    studentId: string,
    query: { mosqueIds: readonly string[]; after: RecitationPosition | null; limit: number },
  ): Promise<Recitation[]> {
    const { after } = query;
    return this.ofStudent(studentId)
      .filter((r) => query.mosqueIds.includes(r.mosqueId))
      .filter((r) => after === null || isOlderThan(r, after))
      .sort(newestFirst)
      .slice(0, query.limit)
      .map((r) => Recitation.restore(r));
  }
  async passingRanges(studentId: string, filter: RecordMosqueFilter = {}): Promise<AyahRange[]> {
    const { mosqueIds } = filter;
    return this.ofStudent(studentId)
      .filter((r) => r.grade !== 'REPEAT')
      .filter((r) => mosqueIds === undefined || mosqueIds.includes(r.mosqueId))
      .sort((a, b) => a.fromGlobal - b.fromGlobal || a.toGlobal - b.toGlobal)
      .map((r) => r.range);
  }

  private ofStudent(studentId: string): RecitationProps[] {
    return [...this.rows.values()].filter((r) => r.studentId === studentId);
  }
}

/**
 * SessionCircleLookup over a plain map of session id → circle and date, and the rows of an
 * optional sessions store (the one late recitations open sessions in).
 */
export class InMemorySessionCircles implements SessionCircleLookup {
  readonly knownSessions = new Map<string, SessionRef>();

  constructor(private readonly sessions?: InMemorySessions) {}

  async sessionRef(sessionId: string): Promise<SessionRef | null> {
    const known = this.knownSessions.get(sessionId);
    if (known) return known;
    const row = this.sessions?.rows.get(sessionId);
    return row ? { circleId: row.circleId, date: row.date } : null;
  }
  async sessionOn(circleId: string, date: string): Promise<string | null> {
    return (await this.sessions?.findByCircleAndDate(circleId, date))?.id ?? null;
  }
}

/** PlacementHistory over the students fake's enrollments, like PrismaPlacementHistory. */
export class InMemoryPlacementHistory implements PlacementHistory {
  constructor(private readonly students: InMemoryStudents) {}

  async placementAt(studentId: string, at: Date): Promise<PastPlacement | null> {
    const covering = this.students
      .enrollmentsOf(studentId)
      .find(
        (e) =>
          e.startedAt.getTime() <= at.getTime() &&
          (e.endedAt === null || at.getTime() < e.endedAt.getTime()),
      );
    return covering ? { circleId: covering.circleId, mosqueId: covering.mosqueId } : null;
  }
}
