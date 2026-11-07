import { Inject, Injectable } from '@nestjs/common';
import { AccessPolicy } from '../../../shared/application/access-policy';
import type { Actor } from '../../../shared/application/actor';
import {
  ATTENDANCE_RECORD_REPOSITORY,
  type AttendanceRecordRepository,
  type StudentAttendance,
} from './attendance-record.repository.port';

/**
 * The student's attendance in a local month (YYYY-MM), as far as the actor may see it: anyone
 * AccessPolicy.assertCanViewStudent lets through, then each record by canViewRecord (a former
 * mosque's manager sees only the records made in that mosque).
 */
@Injectable()
export class ListStudentAttendanceUseCase {
  constructor(
    private readonly access: AccessPolicy,
    @Inject(ATTENDANCE_RECORD_REPOSITORY) private readonly records: AttendanceRecordRepository,
  ) {}

  async execute(actor: Actor, studentId: string, month: string): Promise<StudentAttendance[]> {
    await this.access.assertCanViewStudent(actor, studentId);
    const all = await this.records.listByStudentInMonth(studentId, month);
    const visibleMosques = new Set<string>();
    for (const mosqueId of new Set(all.map((entry) => entry.record.mosqueId))) {
      if (await this.access.canViewRecord(actor, { studentId, mosqueId })) {
        visibleMosques.add(mosqueId);
      }
    }
    return all.filter((entry) => visibleMosques.has(entry.record.mosqueId));
  }
}
