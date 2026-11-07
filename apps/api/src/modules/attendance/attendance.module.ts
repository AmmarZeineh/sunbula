import { Module } from '@nestjs/common';
import { CirclesModule } from '../circles';
import { ATTENDANCE_RECORD_REPOSITORY } from './application/attendance-record.repository.port';
import { ATTENDANCE_ROSTER } from './application/attendance-roster.port';
import { GetTodaySessionUseCase } from './application/get-today-session.use-case';
import { ListStudentAttendanceUseCase } from './application/list-student-attendance.use-case';
import { OpenSessionUseCase } from './application/open-session.use-case';
import { SaveAttendanceUseCase } from './application/save-attendance.use-case';
import { SESSION_REPOSITORY } from './application/session.repository.port';
import { PrismaAttendanceRecordRepository } from './infrastructure/prisma-attendance-record.repository';
import { PrismaAttendanceRoster } from './infrastructure/prisma-attendance-roster';
import { PrismaSessionRepository } from './infrastructure/prisma-session.repository';
import { AttendanceController } from './presentation/attendance.controller';

/** Revisions and the notification outbox come from the global shared modules. */
@Module({
  imports: [CirclesModule],
  controllers: [AttendanceController],
  providers: [
    { provide: SESSION_REPOSITORY, useClass: PrismaSessionRepository },
    { provide: ATTENDANCE_RECORD_REPOSITORY, useClass: PrismaAttendanceRecordRepository },
    { provide: ATTENDANCE_ROSTER, useClass: PrismaAttendanceRoster },
    GetTodaySessionUseCase,
    OpenSessionUseCase,
    SaveAttendanceUseCase,
    ListStudentAttendanceUseCase,
  ],
})
export class AttendanceModule {}
