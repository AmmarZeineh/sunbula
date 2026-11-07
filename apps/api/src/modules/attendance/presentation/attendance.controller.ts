import { Body, Controller, Get, HttpStatus, Param, Post, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { GetTodaySessionUseCase } from '../application/get-today-session.use-case';
import { ListStudentAttendanceUseCase } from '../application/list-student-attendance.use-case';
import { OpenSessionUseCase } from '../application/open-session.use-case';
import { SaveAttendanceUseCase } from '../application/save-attendance.use-case';
import {
  AttendanceCircleParamsDto,
  AttendanceSessionParamsDto,
  AttendanceStudentParamsDto,
  OpenSessionDto,
  SaveAttendanceDto,
  SaveAttendanceResponseDto,
  SessionDto,
  StudentAttendanceEntryDto,
  StudentAttendanceQueryDto,
  TodaySessionResponseDto,
} from './attendance.dto';
import {
  presentSavedAttendance,
  presentSession,
  presentStudentAttendance,
  presentTodaySession,
} from './attendance.presenter';

/** Sessions and attendance. Every use case asserts its own access rule. */
@ApiTags('attendance')
@ApiBearerAuth('bearer')
@Controller()
export class AttendanceController {
  constructor(
    private readonly getTodaySession: GetTodaySessionUseCase,
    private readonly openSession: OpenSessionUseCase,
    private readonly saveAttendance: SaveAttendanceUseCase,
    private readonly listStudentAttendance: ListStudentAttendanceUseCase,
  ) {}

  @Get('circles/:id/sessions/today')
  @ApiResponseBody(HttpStatus.OK, TodaySessionResponseDto)
  async today(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
  ): Promise<TodaySessionResponseDto> {
    return presentTodaySession(await this.getTodaySession.execute(actor, params.id));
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
