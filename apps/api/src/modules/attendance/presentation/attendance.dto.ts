import {
  circleIdParamsSchema,
  circleSessionDateParamsSchema,
  circleSessionsQuerySchema,
  openSessionRequestSchema,
  saveAttendanceRequestSchema,
  saveAttendanceResponseSchema,
  sessionIdParamsSchema,
  sessionSchema,
  studentAttendanceEntrySchema,
  studentAttendanceQuerySchema,
  studentIdParamsSchema,
  syncAttendanceRequestSchema,
  syncAttendanceResponseSchema,
  todaySessionResponseSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class AttendanceCircleParamsDto extends createZodDto(circleIdParamsSchema) {}
export class CircleSessionDateParamsDto extends createZodDto(circleSessionDateParamsSchema) {}
export class CircleSessionsQueryDto extends createZodDto(circleSessionsQuerySchema) {}
export class AttendanceSessionParamsDto extends createZodDto(sessionIdParamsSchema) {}
export class AttendanceStudentParamsDto extends createZodDto(studentIdParamsSchema) {}
export class OpenSessionDto extends createZodDto(openSessionRequestSchema) {}
export class SaveAttendanceDto extends createZodDto(saveAttendanceRequestSchema) {}
export class SyncAttendanceDto extends createZodDto(syncAttendanceRequestSchema) {}
export class SyncAttendanceResponseDto extends createZodDto(syncAttendanceResponseSchema) {}
export class StudentAttendanceQueryDto extends createZodDto(studentAttendanceQuerySchema) {}
export class SessionDto extends createZodDto(sessionSchema) {}
export class TodaySessionResponseDto extends createZodDto(todaySessionResponseSchema) {}
export class SaveAttendanceResponseDto extends createZodDto(saveAttendanceResponseSchema) {}
export class StudentAttendanceEntryDto extends createZodDto(studentAttendanceEntrySchema) {}
