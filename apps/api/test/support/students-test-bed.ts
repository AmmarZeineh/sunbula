import { AssignTeacherUseCase } from '../../src/modules/circles/application/assign-teacher.use-case';
import { Circle } from '../../src/modules/circles/domain/circle';
import {
  type CreatedStudent,
  CreateStudentUseCase,
  type NewStudent,
} from '../../src/modules/students/application/create-student.use-case';
import { DeactivateStudentUseCase } from '../../src/modules/students/application/deactivate-student.use-case';
import type { Student } from '../../src/modules/students/domain/student';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import type { Actor } from '../../src/shared/application/actor';
import { PhoneNumber } from '../../src/shared/domain/phone-number';
import { InMemoryRevisions } from './attendance-fakes';
import { circlesTestBed } from './circles-test-bed';
import { isStaff, rolesConfinedToMosque } from './confinement';
import { FakeAccessRead } from './mosque-fakes';
import {
  InMemoryGuardianships,
  InMemoryStudentCreationKeys,
  InMemoryStudents,
  InMemoryTransferCodes,
  studentAccessLookup,
} from './student-fakes';

export { UNKNOWN_ID } from './circles-test-bed';

/** The platform admin of every students test bed (holds no other role). */
export const PLATFORM_ADMIN: Actor = { accountId: 'platform-admin' };

/** The result of a create that must have made a new student (not a replay). */
export function asNew(result: CreatedStudent): NewStudent {
  if (!result.created) throw new Error('expected a new student, got a replay');
  return result;
}

/**
 * Wires students use cases against in-memory stores: mosque `mosque` (manager `manager`) has
 * circles `circleA` (teacher `teacherA`) and `circleB` (teacher `teacherB`); `otherMosque`
 * (manager `otherManager`) has `otherCircle` (teacher `otherTeacher`). Teachers have passwords.
 * `deactivate` revokes into `transferCodes`, the store the transfer use cases should share.
 * `admin` is a platform admin.
 */
export async function studentsTestBed() {
  const bed = circlesTestBed();
  const students = new InMemoryStudents();
  const guardianships = new InMemoryGuardianships(bed.accounts, students, bed.mosques);
  const access = new AccessPolicy(
    new FakeAccessRead(
      [PLATFORM_ADMIN.accountId],
      bed.mosques,
      (id) => bed.circles.access(id),
      studentAccessLookup(students, guardianships),
      rolesConfinedToMosque({ ...bed, students, guardianships }),
      isStaff(bed),
      async (circleId) => bed.teacherAssignments.historyOf(circleId),
    ),
  );
  // One journal of row locks across circles and students, to check the lock order.
  students.lockLog = bed.circles.lockLog;
  bed.circles.activeStudentsIn = async (circleId) =>
    (await students.listByCircle(circleId)).length > 0;

  /** A circle with a new teacher account (with a password unless `withPassword` is false). */
  async function addCircle(
    mosqueId: string,
    name: string,
    teacherPhone: string,
    withPassword = true,
  ) {
    const teacher = bed.accounts.add(
      PhoneNumber.parse(teacherPhone),
      withPassword ? 'hashed:pw' : null,
    );
    const circle = Circle.create(
      { mosqueId, name, teacherAccountId: teacher.id, scheduleDays: [0] },
      bed.clock,
    );
    await bed.addCircleRow(circle);
    return { circle, teacher: { accountId: teacher.id } as Actor };
  }

  const a = await addCircle(bed.mosque.id, 'A', '+963944000010');
  const b = await addCircle(bed.mosque.id, 'B', '+963944000011');
  const other = await addCircle(bed.otherMosque.id, 'Other', '+963944000012');

  const creationKeys = new InMemoryStudentCreationKeys();
  const transferCodes = new InMemoryTransferCodes();
  const revisions = new InMemoryRevisions();
  const deactivate = new DeactivateStudentUseCase(access, students, transferCodes, bed.clock);
  const create = new CreateStudentUseCase(
    access,
    students,
    guardianships,
    bed.circles,
    bed.resolver,
    creationKeys,
    bed.clock,
  );

  /**
   * Adds a student to circle A through the real use case (as teacher A by default); every
   * guardian is named 'Guardian' (kept only for accounts that had no name).
   */
  async function seedStudent(
    guardianPhones: string[] = ['+963944000100'],
    by: Actor = a.teacher,
    circleId: string = a.circle.id,
  ): Promise<Student> {
    const guardians = guardianPhones.map((phone) => ({ phone, name: 'Guardian' }));
    return (await create.execute(by, circleId, { fullName: 'Omar', gender: 'MALE', guardians }))
      .student;
  }

  /** Hands a circle over to another teacher, keeping the teacher history, as PUT /teacher does. */
  const assignTeacher = new AssignTeacherUseCase(
    access,
    bed.circles,
    bed.resolver,
    bed.profiles,
    bed.teacherAssignments,
    bed.clock,
  );

  async function archive(circle: Circle): Promise<void> {
    circle.archive(bed.clock);
    await bed.circles.save(circle);
  }

  async function accountIdOf(phone: string): Promise<string> {
    const account = await bed.accounts.findByPhone(PhoneNumber.parse(phone));
    if (!account) throw new Error(`no account for ${phone}`);
    return account.id;
  }

  return {
    ...bed,
    students,
    guardianships,
    access,
    create,
    creationKeys,
    transferCodes,
    revisions,
    deactivate,
    admin: PLATFORM_ADMIN,
    circleA: a.circle,
    circleB: b.circle,
    otherCircle: other.circle,
    teacherA: a.teacher,
    teacherB: b.teacher,
    otherTeacher: other.teacher,
    seedStudent,
    addCircle,
    assignTeacher,
    archive,
    lockLog: bed.circles.lockLog,
    accountIdOf,
  };
}
