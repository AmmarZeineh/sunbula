import { Module } from '@nestjs/common';
import { CirclesModule } from '../circles';
import { ATTENDANCE_RECORD_REPOSITORY } from './application/attendance-record.repository.port';
import { ATTENDANCE_ROSTER } from './application/attendance-roster.port';
import { GetSessionSheetUseCase } from './application/get-session-sheet.use-case';
import { GetTodaySessionUseCase } from './application/get-today-session.use-case';
import { ListCircleSessionsUseCase } from './application/list-circle-sessions.use-case';
import { ListStudentAttendanceUseCase } from './application/list-student-attendance.use-case';
import { OpenSessionUseCase } from './application/open-session.use-case';
import { RecordedSessionOpener } from './application/recorded-session-opener';
import { SaveAttendanceUseCase } from './application/save-attendance.use-case';
import { SESSION_REPOSITORY } from './application/session.repository.port';
import { SyncAttendanceUseCase } from './application/sync-attendance.use-case';
import { PrismaAttendanceRecordRepository } from './infrastructure/prisma-attendance-record.repository';
import { PrismaAttendanceRoster } from './infrastructure/prisma-attendance-roster';
import { PrismaSessionRepository } from './infrastructure/prisma-session.repository';
import { AttendanceController } from './presentation/attendance.controller';

/** Revisions and the notification outbox come from global modules. */
@Module({
  imports: [CirclesModule],
  controllers: [AttendanceController],
  providers: [
    { provide: SESSION_REPOSITORY, useClass: PrismaSessionRepository },
    { provide: ATTENDANCE_RECORD_REPOSITORY, useClass: PrismaAttendanceRecordRepository },
    { provide: ATTENDANCE_ROSTER, useClass: PrismaAttendanceRoster },
    GetTodaySessionUseCase,
    GetSessionSheetUseCase,
    ListCircleSessionsUseCase,
    OpenSessionUseCase,
    SaveAttendanceUseCase,
    SyncAttendanceUseCase,
    RecordedSessionOpener,
    ListStudentAttendanceUseCase,
  ],
  // The recitation module opens the session a late recitation names by date through it.
  exports: [RecordedSessionOpener],
})
export class AttendanceModule {}
