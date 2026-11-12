import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Enrollment as EnrollmentRow, Student as StudentRow } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type { StudentRepository } from '../application/student.repository.port';
import { Student } from '../domain/student';

type StudentWithOpenEnrollment = StudentRow & { enrollments: EnrollmentRow[] };

const WITH_OPEN_ENROLLMENT = { enrollments: { where: { endedAt: null } } } as const;

// UUIDv7 ids sort by creation time; createdAt first keeps the order explicit.
const OLDEST_FIRST = [{ createdAt: 'asc' as const }, { id: 'asc' as const }];

function toDomain(row: StudentWithOpenEnrollment): Student {
  // The domain never clears currentMosqueId; a null here means the row was edited by hand.
  if (row.currentMosqueId === null) throw new Error(`Student ${row.id} has no mosque`);
  const open = row.enrollments[0] ?? null;
  return Student.restore(
    {
      id: row.id,
      fullName: row.fullName,
      gender: row.gender,
      status: row.status,
      currentCircleId: row.currentCircleId,
      currentMosqueId: row.currentMosqueId,
      createdAt: row.createdAt,
    },
    open && {
      id: open.id,
      studentId: open.studentId,
      circleId: open.circleId,
      mosqueId: open.mosqueId,
      startedAt: open.startedAt,
      endedAt: open.endedAt,
    },
  );
}

@Injectable()
export class PrismaStudentRepository implements StudentRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findById(id: string): Promise<Student | null> {
    // A malformed id cannot name a student; avoids a 500 from the uuid cast.
    if (!isUuid(id)) return null;
    const row = await this.txHost.tx.student.findUnique({
      where: { id },
      include: WITH_OPEN_ENROLLMENT,
    });
    return row ? toDomain(row) : null;
  }

  async findByIdForUpdate(id: string): Promise<Student | null> {
    if (!isUuid(id)) return null;
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Student" WHERE "id" = ${id}::uuid FOR UPDATE`;
    // Read after the lock is granted, so the state is the one the previous writer committed.
    return locked.length > 0 ? this.findById(id) : null;
  }

  async listByCircle(circleId: string): Promise<Student[]> {
    const rows = await this.txHost.tx.student.findMany({
      where: { currentCircleId: circleId },
      include: WITH_OPEN_ENROLLMENT,
      orderBy: OLDEST_FIRST,
    });
    return rows.map(toDomain);
  }

  async listByMosque(mosqueId: string): Promise<Student[]> {
    const rows = await this.txHost.tx.student.findMany({
      where: { currentMosqueId: mosqueId },
      include: WITH_OPEN_ENROLLMENT,
      orderBy: OLDEST_FIRST,
    });
    return rows.map(toDomain);
  }

  async save(student: Student): Promise<void> {
    const { id, ...data } = student.toProps();
    const tx = this.txHost.tx;
    await tx.student.upsert({
      where: { id },
      create: { id, ...data },
      update: {
        fullName: data.fullName,
        gender: data.gender,
        status: data.status,
        currentCircleId: data.currentCircleId,
        currentMosqueId: data.currentMosqueId,
      },
    });
    // Sequential and in order: an ended enrollment is written before the one opened after it,
    // so the partial unique index on open enrollments never sees two at once.
    for (const enrollment of student.enrollmentChanges()) {
      const { id: enrollmentId, ...row } = enrollment.toProps();
      await tx.enrollment.upsert({
        where: { id: enrollmentId },
        create: { id: enrollmentId, ...row },
        update: { endedAt: row.endedAt },
      });
    }
  }
}
