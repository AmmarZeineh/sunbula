import type { CircleAccess } from '../../src/shared/application/access-read.port';
import type {
  CircleRepository,
  TaughtCircle,
} from '../../src/modules/circles/application/circle.repository.port';
import type { TeacherAssignmentRepository } from '../../src/modules/circles/application/teacher-assignment.repository.port';
import { Circle } from '../../src/modules/circles/domain/circle';
import {
  TeacherAssignment,
  type TeacherAssignmentProps,
} from '../../src/modules/circles/domain/teacher-assignment';
import type { InMemoryMosques } from './mosque-fakes';

/** In-memory CircleRepository; joins mosque names from an InMemoryMosques store. */
export class InMemoryCircles implements CircleRepository {
  readonly byId = new Map<string, Circle>();
  /** Backs hasActiveStudents; the students test bed points it at its student store. */
  activeStudentsIn: (circleId: string) => Promise<boolean> = async () => false;

  constructor(private readonly mosques: InMemoryMosques) {}

  async findById(id: string): Promise<Circle | null> {
    const stored = this.byId.get(id);
    return stored ? Circle.restore(stored.toProps()) : null;
  }
  /** Records lock requests so tests can check that writes lock the circle. */
  readonly lockedIds: string[] = [];
  findByIdForUpdate(id: string): Promise<Circle | null> {
    this.lockedIds.push(id);
    return this.findById(id);
  }
  async listByMosque(mosqueId: string, options: { includeArchived: boolean }): Promise<Circle[]> {
    return [...this.byId.values()]
      .filter((c) => c.mosqueId === mosqueId && (options.includeArchived || c.isActive))
      .map((c) => Circle.restore(c.toProps()));
  }
  async listActiveTaughtBy(accountId: string): Promise<TaughtCircle[]> {
    const taught: TaughtCircle[] = [];
    for (const circle of this.byId.values()) {
      if (!circle.isActive || circle.teacherAccountId !== accountId) continue;
      const mosque = await this.mosques.findById(circle.mosqueId);
      if (!mosque?.isActive) continue;
      taught.push({
        circleId: circle.id,
        circleName: circle.name,
        mosqueId: mosque.id,
        mosqueName: mosque.name,
      });
    }
    return taught;
  }
  hasActiveStudents(circleId: string): Promise<boolean> {
    return this.activeStudentsIn(circleId);
  }
  async save(circle: Circle): Promise<void> {
    this.byId.set(circle.id, Circle.restore(circle.toProps()));
  }

  /** Backs FakeAccessRead's circle lookup. */
  async access(circleId: string): Promise<CircleAccess | null> {
    const circle = this.byId.get(circleId);
    return circle
      ? {
          mosqueId: circle.mosqueId,
          teacherAccountId: circle.teacherAccountId,
          status: circle.status,
        }
      : null;
  }
}

/** In-memory TeacherAssignmentRepository with the partial unique index on open assignments. */
export class InMemoryTeacherAssignments implements TeacherAssignmentRepository {
  readonly rows = new Map<string, TeacherAssignmentProps>();

  async findOpen(circleId: string): Promise<TeacherAssignment | null> {
    const row = [...this.rows.values()].find((r) => r.circleId === circleId && r.endedAt === null);
    return row ? TeacherAssignment.restore(row) : null;
  }
  async save(assignment: TeacherAssignment): Promise<void> {
    const row = assignment.toProps();
    const open = await this.findOpen(row.circleId);
    if (row.endedAt === null && open && open.id !== row.id) {
      throw new Error('unique violation: CircleTeacherAssignment_circleId_open_key');
    }
    this.rows.set(row.id, row);
  }

  /** Backs FakeAccessRead.wasTeacherOf, like PrismaAccessReadAdapter. */
  async covers(accountId: string, circleId: string, at: Date): Promise<boolean> {
    return [...this.rows.values()].some(
      (row) =>
        row.accountId === accountId &&
        row.circleId === circleId &&
        TeacherAssignment.restore(row).covers(at),
    );
  }
  /** The circle's assignments, oldest first. */
  historyOf(circleId: string): TeacherAssignmentProps[] {
    return [...this.rows.values()]
      .filter((row) => row.circleId === circleId)
      .sort((a, b) => a.startedAt.getTime() - b.startedAt.getTime());
  }
}
