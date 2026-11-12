import type { StudentPlacement } from '../../src/shared/application/access-read.port';
import type {
  GuardedStudent,
  GuardianView,
  GuardianshipRepository,
} from '../../src/modules/students/application/guardianship.repository.port';
import {
  type StudentCreationKey,
  type StudentCreationKeyRepository,
  StudentCreationKeyTakenError,
} from '../../src/modules/students/application/student-creation-key.repository.port';
import type { StudentRepository } from '../../src/modules/students/application/student.repository.port';
import type { TransferCodeRepository } from '../../src/modules/students/application/transfer-code.repository.port';
import type { EnrollmentProps } from '../../src/modules/students/domain/enrollment';
import {
  Guardianship,
  type GuardianshipProps,
} from '../../src/modules/students/domain/guardianship';
import { Student, type StudentProps } from '../../src/modules/students/domain/student';
import {
  TransferCode,
  type TransferCodeProps,
} from '../../src/modules/students/domain/transfer-code';
import type { InMemoryAccounts } from './identity-fakes';
import type { InMemoryMosques } from './mosque-fakes';
import type { StudentAccessLookup } from './mosque-fakes';

const byCreation = <T extends { id: string }>(a: T, b: T) => a.id.localeCompare(b.id);

/**
 * In-memory StudentRepository storing rows like the database, including the partial unique
 * index on open enrollments (a save that would leave two open ones throws).
 */
export class InMemoryStudents implements StudentRepository {
  readonly rows = new Map<string, StudentProps>();
  readonly enrollments = new Map<string, EnrollmentProps>();

  async findById(id: string): Promise<Student | null> {
    const row = this.rows.get(id);
    return row ? Student.restore(row, this.openEnrollmentOf(id)) : null;
  }
  /** Records the lock request so tests can check that writes lock the student. */
  readonly lockedIds: string[] = [];
  /** Every row lock taken, as `student:<id>` (see InMemoryCircles.lockLog). */
  lockLog: string[] = [];
  async findByIdForUpdate(id: string): Promise<Student | null> {
    this.lockedIds.push(id);
    this.lockLog.push(`student:${id}`);
    return this.findById(id);
  }
  async listByCircle(circleId: string): Promise<Student[]> {
    return this.list((s) => s.currentCircleId === circleId);
  }
  async listByMosque(mosqueId: string): Promise<Student[]> {
    return this.list((s) => s.currentMosqueId === mosqueId);
  }
  async save(student: Student): Promise<void> {
    this.rows.set(student.id, student.toProps());
    for (const enrollment of student.enrollmentChanges()) {
      const row = enrollment.toProps();
      const other = this.openEnrollmentOf(row.studentId);
      if (row.endedAt === null && other && other.id !== row.id) {
        throw new Error('unique violation: Enrollment_studentId_open_key');
      }
      this.enrollments.set(row.id, row);
    }
  }

  enrollmentsOf(studentId: string): EnrollmentProps[] {
    return [...this.enrollments.values()].filter((e) => e.studentId === studentId).sort(byCreation);
  }

  private openEnrollmentOf(studentId: string): EnrollmentProps | null {
    return this.enrollmentsOf(studentId).find((e) => e.endedAt === null) ?? null;
  }

  private list(match: (s: StudentProps) => boolean): Student[] {
    return [...this.rows.values()]
      .filter(match)
      .sort(byCreation)
      .map((s) => Student.restore(s, this.openEnrollmentOf(s.id)));
  }
}

/** In-memory GuardianshipRepository; joins phones from accounts and mosque names from mosques. */
export class InMemoryGuardianships implements GuardianshipRepository {
  readonly rows = new Map<string, GuardianshipProps>();

  constructor(
    private readonly accounts: InMemoryAccounts,
    private readonly students: InMemoryStudents,
    private readonly mosques: InMemoryMosques,
  ) {}

  async findActive(studentId: string, accountId: string): Promise<Guardianship | null> {
    const row = this.active(studentId).find((g) => g.accountId === accountId);
    return row ? Guardianship.restore(row) : null;
  }
  async countActive(studentId: string): Promise<number> {
    return this.active(studentId).length;
  }
  async listActiveWithAccounts(studentId: string): Promise<GuardianView[]> {
    return this.active(studentId).map((g) => ({
      accountId: g.accountId,
      phone: this.accounts.byId.get(g.accountId)?.phone ?? '',
      fullName: this.accounts.byId.get(g.accountId)?.fullName ?? null,
      addedAt: g.addedAt,
    }));
  }
  async listActiveStudentsOf(accountId: string): Promise<GuardedStudent[]> {
    const guarded: GuardedStudent[] = [];
    for (const g of this.allActive().filter((r) => r.accountId === accountId)) {
      const student = this.students.rows.get(g.studentId);
      if (!student) continue;
      const mosque = await this.mosques.findById(student.currentMosqueId);
      guarded.push({
        studentId: student.id,
        studentName: student.fullName,
        mosqueName: mosque?.name ?? null,
      });
    }
    return guarded;
  }
  async save(guardianship: Guardianship): Promise<void> {
    const row = guardianship.toProps();
    const clash = this.active(row.studentId).find(
      (g) => g.accountId === row.accountId && g.id !== row.id,
    );
    if (row.removedAt === null && clash) {
      throw new Error('unique violation: StudentGuardian_studentId_accountId_active_key');
    }
    this.rows.set(row.id, row);
  }

  private allActive(): GuardianshipProps[] {
    return [...this.rows.values()].filter((g) => g.removedAt === null).sort(byCreation);
  }
  private active(studentId: string): GuardianshipProps[] {
    return this.allActive().filter((g) => g.studentId === studentId);
  }
}

/** Backs FakeAccessRead's student lookups with the in-memory stores. */
export function studentAccessLookup(
  students: InMemoryStudents,
  guardianships: InMemoryGuardianships,
): StudentAccessLookup {
  return {
    async studentPlacement(studentId: string): Promise<StudentPlacement | null> {
      const row = students.rows.get(studentId);
      return row
        ? { currentCircleId: row.currentCircleId, currentMosqueId: row.currentMosqueId }
        : null;
    },
    async isActiveGuardian(studentId: string, accountId: string): Promise<boolean> {
      return (await guardianships.findActive(studentId, accountId)) !== null;
    },
    async enrollmentMosqueIds(studentId: string): Promise<string[]> {
      return [...new Set(students.enrollmentsOf(studentId).map((e) => e.mosqueId))];
    },
  };
}

/** In-memory TransferCodeRepository with the unique index on codeHash. */
export class InMemoryTransferCodes implements TransferCodeRepository {
  readonly rows = new Map<string, TransferCodeProps>();

  async findByCodeHash(codeHash: string): Promise<TransferCode | null> {
    const row = [...this.rows.values()].find((c) => c.codeHash === codeHash);
    return row ? TransferCode.restore(row) : null;
  }
  async revokeOpenForStudent(studentId: string, by: string, at: Date): Promise<void> {
    for (const row of this.rows.values()) {
      if (row.studentId === studentId && row.usedAt === null && row.revokedAt === null) {
        this.rows.set(row.id, { ...row, revokedAt: at, revokedBy: by });
      }
    }
  }
  async save(code: TransferCode): Promise<void> {
    const row = code.toProps();
    const clash = [...this.rows.values()].find(
      (c) => c.codeHash === row.codeHash && c.id !== row.id,
    );
    if (clash) throw new Error('unique violation: TransferCode_codeHash_key');
    this.rows.set(row.id, row);
  }

  ofStudent(studentId: string): TransferCodeProps[] {
    return [...this.rows.values()].filter((c) => c.studentId === studentId).sort(byCreation);
  }
}

/** In-memory StudentCreationKeyRepository with the primary key on idempotencyKey. */
export class InMemoryStudentCreationKeys implements StudentCreationKeyRepository {
  readonly rows = new Map<string, StudentCreationKey>();
  /**
   * Simulates a concurrent request that committed the key after this one looked it up: the next
   * find answers null, so the insert that follows loses on the key.
   */
  hideNextLookup = false;

  async find(idempotencyKey: string): Promise<StudentCreationKey | null> {
    if (this.hideNextLookup) {
      this.hideNextLookup = false;
      return null;
    }
    const row = this.rows.get(idempotencyKey);
    return row ? { ...row } : null;
  }
  async insert(key: StudentCreationKey): Promise<void> {
    if (this.rows.has(key.idempotencyKey)) {
      throw new StudentCreationKeyTakenError(key.idempotencyKey);
    }
    this.rows.set(key.idempotencyKey, { ...key });
  }
}
