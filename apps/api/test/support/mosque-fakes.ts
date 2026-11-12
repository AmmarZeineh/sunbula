import type {
  AccessReadPort,
  CircleAccess,
  MosqueAccessStatus,
  StudentPlacement,
  TeachingStint,
} from '../../src/shared/application/access-read.port';
import type {
  ManagedMosqueSummary,
  MosqueRepository,
} from '../../src/modules/mosques/application/mosque.repository.port';
import { Mosque } from '../../src/modules/mosques/domain/mosque';

/** In-memory test doubles for mosques unit tests. Stores copies, like a database. */
export class InMemoryMosques implements MosqueRepository {
  readonly byId = new Map<string, Mosque>();
  /** Mosque ids locked through findByIdForUpdate, so tests can check that writes lock. */
  readonly lockedIds: string[] = [];

  async findById(id: string): Promise<Mosque | null> {
    const stored = this.byId.get(id);
    return stored ? Mosque.restore(stored.toProps()) : null;
  }
  findByIdForUpdate(id: string): Promise<Mosque | null> {
    this.lockedIds.push(id);
    return this.findById(id);
  }
  async list(): Promise<Mosque[]> {
    return [...this.byId.values()].map((m) => Mosque.restore(m.toProps()));
  }
  /** Backs the counts of listActiveManagedBy; tests that need them point it at their stores. */
  activeCountsOf: (
    mosqueId: string,
  ) => Promise<{ activeCircleCount: number; activeStudentCount: number }> = async () => ({
    activeCircleCount: 0,
    activeStudentCount: 0,
  });
  async listActiveManagedBy(accountId: string): Promise<ManagedMosqueSummary[]> {
    const managed = (await this.list()).filter(
      (m) => m.isActive && m.managerAccountId === accountId,
    );
    return Promise.all(
      managed.map(async (m) => ({
        mosqueId: m.id,
        mosqueName: m.name,
        ...(await this.activeCountsOf(m.id)),
      })),
    );
  }
  async save(mosque: Mosque): Promise<void> {
    this.byId.set(mosque.id, Mosque.restore(mosque.toProps()));
  }
}

/** The student half of AccessReadPort, backed by the students fakes. */
export interface StudentAccessLookup {
  studentPlacement(studentId: string): Promise<StudentPlacement | null>;
  isActiveGuardian(studentId: string, accountId: string): Promise<boolean>;
  enrollmentMosqueIds(studentId: string): Promise<string[]>;
}

const NO_STUDENTS: StudentAccessLookup = {
  studentPlacement: async () => null,
  isActiveGuardian: async () => false,
  enrollmentMosqueIds: async () => [],
};

/**
 * AccessReadPort over a fixed admin list, an InMemoryMosques store and optional circle, student
 * and teacher-history lookups.
 */
export class FakeAccessRead implements AccessReadPort {
  constructor(
    private readonly admins: string[],
    private readonly mosques: InMemoryMosques = new InMemoryMosques(),
    private readonly circles: (circleId: string) => Promise<CircleAccess | null> = async () => null,
    private readonly students: StudentAccessLookup = NO_STUDENTS,
    private readonly confined: (
      accountId: string,
      mosqueId: string,
    ) => Promise<boolean> = async () => false,
    private readonly staff: (accountId: string) => Promise<boolean> = async () => false,
    private readonly history: (circleId: string) => Promise<TeachingStint[]> = async () => [],
  ) {}
  async isPlatformAdmin(accountId: string): Promise<boolean> {
    return this.admins.includes(accountId);
  }
  async managerOf(mosqueId: string): Promise<string | null> {
    return (await this.mosques.findById(mosqueId))?.managerAccountId ?? null;
  }
  async mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null> {
    return (await this.mosques.findById(mosqueId))?.status ?? null;
  }
  circle(circleId: string): Promise<CircleAccess | null> {
    return this.circles(circleId);
  }
  teachingHistory(circleId: string): Promise<TeachingStint[]> {
    return this.history(circleId);
  }
  studentPlacement(studentId: string): Promise<StudentPlacement | null> {
    return this.students.studentPlacement(studentId);
  }
  isActiveGuardian(studentId: string, accountId: string): Promise<boolean> {
    return this.students.isActiveGuardian(studentId, accountId);
  }
  enrollmentMosqueIds(studentId: string): Promise<string[]> {
    return this.students.enrollmentMosqueIds(studentId);
  }
  accountRolesConfinedToMosque(accountId: string, mosqueId: string): Promise<boolean> {
    return this.confined(accountId, mosqueId);
  }
  accountIsStaff(accountId: string): Promise<boolean> {
    return this.staff(accountId);
  }
}
