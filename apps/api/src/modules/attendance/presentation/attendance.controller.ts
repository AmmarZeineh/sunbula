import { Body, Controller, Get, HttpStatus, Param, Post, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { GetSessionSheetUseCase } from '../application/get-session-sheet.use-case';
import { GetTodaySessionUseCase } from '../application/get-today-session.use-case';
import { ListCircleSessionsUseCase } from '../application/list-circle-sessions.use-case';
import { ListStudentAttendanceUseCase } from '../application/list-student-attendance.use-case';
import { OpenSessionUseCase } from '../application/open-session.use-case';
import { SaveAttendanceUseCase } from '../application/save-attendance.use-case';
import { SyncAttendanceUseCase } from '../application/sync-attendance.use-case';
import {
  AttendanceCircleParamsDto,
  AttendanceSessionParamsDto,
  AttendanceStudentParamsDto,
  CircleSessionDateParamsDto,
  CircleSessionsQueryDto,
  OpenSessionDto,
  SaveAttendanceDto,
  SaveAttendanceResponseDto,
  SessionDto,
  StudentAttendanceEntryDto,
  StudentAttendanceQueryDto,
  SyncAttendanceDto,
  SyncAttendanceResponseDto,
  TodaySessionResponseDto,
} from './attendance.dto';
import {
  presentSavedAttendance,
  presentSession,
  presentSessionSheet,
  presentStudentAttendance,
  presentSyncedAttendance,
} from './attendance.presenter';

/** Sessions and attendance. Every use case asserts its own access rule. */
@ApiTags('attendance')
@ApiBearerAuth('bearer')
@Controller()
export class AttendanceController {
  constructor(
    private readonly getTodaySession: GetTodaySessionUseCase,
    private readonly getSessionSheet: GetSessionSheetUseCase,
    private readonly listCircleSessions: ListCircleSessionsUseCase,
    private readonly openSession: OpenSessionUseCase,
    private readonly saveAttendance: SaveAttendanceUseCase,
    private readonly syncAttendance: SyncAttendanceUseCase,
    private readonly listStudentAttendance: ListStudentAttendanceUseCase,
  ) {}

  @Get('circles/:id/sessions/today')
  @ApiResponseBody(HttpStatus.OK, TodaySessionResponseDto)
  async today(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
  ): Promise<TodaySessionResponseDto> {
    return presentSessionSheet(await this.getTodaySession.execute(actor, params.id));
  }

  // Declared after `today`, so /sessions/today never reaches the :date route.
  @Get('circles/:id/sessions/:date')
  @ApiResponseBody(HttpStatus.OK, TodaySessionResponseDto)
  async sheet(
    @CurrentActor() actor: Actor,
    @Param() params: CircleSessionDateParamsDto,
  ): Promise<TodaySessionResponseDto> {
    return presentSessionSheet(await this.getSessionSheet.execute(actor, params.id, params.date));
  }

  /** The offline queue's attendance: by circle and date, opening the session if needed. */
  @Put('circles/:id/sessions/:date/attendance')
  @ApiResponseBody(HttpStatus.OK, SyncAttendanceResponseDto)
  async sync(
    @CurrentActor() actor: Actor,
    @Param() params: CircleSessionDateParamsDto,
    @Body() body: SyncAttendanceDto,
  ): Promise<SyncAttendanceResponseDto> {
    const synced = await this.syncAttendance.execute(actor, {
      circleId: params.id,
      date: params.date,
      records: body.records.map((record) => ({
        clientRecordId: record.clientRecordId,
        studentId: record.studentId,
        status: record.status,
        recordedAt: new Date(record.recordedAt),
      })),
    });
    return presentSyncedAttendance(synced);
  }

  @Get('circles/:id/sessions')
  @ApiResponseBody(HttpStatus.OK, [SessionDto])
  async list(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
    @Query() query: CircleSessionsQueryDto,
  ): Promise<SessionDto[]> {
    const sessions = await this.listCircleSessions.execute(actor, params.id, query.from, query.to);
    return sessions.map(presentSession);
  }

  @Post('circles/:id/sessions')
  @ApiResponseBody(HttpStatus.CREATED, SessionDto)
  async open(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
    @Body() body: OpenSessionDto,
  ): Promise<SessionDto> {
    return presentSession(await this.openSession.execute(actor, params.id, body.date));
  }

  @Put('sessions/:id/attendance')
  @ApiResponseBody(HttpStatus.OK, SaveAttendanceResponseDto)
  async save(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceSessionParamsDto,
    @Body() body: SaveAttendanceDto,
  ): Promise<SaveAttendanceResponseDto> {
    return presentSavedAttendance(
      await this.saveAttendance.execute(actor, params.id, body.records),
    );
  }

  @Get('students/:id/attendance')
  @ApiResponseBody(HttpStatus.OK, [StudentAttendanceEntryDto])
  async listForStudent(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceStudentParamsDto,
    @Query() query: StudentAttendanceQueryDto,
  ): Promise<StudentAttendanceEntryDto[]> {
    const entries = await this.listStudentAttendance.execute(actor, params.id, query.month);
    return entries.map(presentStudentAttendance);
  }
}
