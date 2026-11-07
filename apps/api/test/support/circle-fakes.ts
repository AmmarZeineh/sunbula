import type { CircleAccess } from '../../src/shared/application/access-read.port';
import type {
  CircleRepository,
  TaughtCircle,
} from '../../src/modules/circles/application/circle.repository.port';
import { Circle } from '../../src/modules/circles/domain/circle';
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
