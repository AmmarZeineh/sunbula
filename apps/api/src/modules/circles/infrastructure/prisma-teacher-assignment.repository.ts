import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { validate as isUuid } from 'uuid';
import type { TeacherAssignmentRepository } from '../application/teacher-assignment.repository.port';
import { TeacherAssignment } from '../domain/teacher-assignment';

@Injectable()
export class PrismaTeacherAssignmentRepository implements TeacherAssignmentRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findOpen(circleId: string): Promise<TeacherAssignment | null> {
    if (!isUuid(circleId)) return null;
    const row = await this.txHost.tx.circleTeacherAssignment.findFirst({
      where: { circleId, endedAt: null },
    });
    return row ? TeacherAssignment.restore(row) : null;
  }

  async save(assignment: TeacherAssignment): Promise<void> {
    const { id, ...data } = assignment.toProps();
    await this.txHost.tx.circleTeacherAssignment.upsert({
      where: { id },
      create: { id, ...data },
      update: { endedAt: data.endedAt },
    });
  }
}
