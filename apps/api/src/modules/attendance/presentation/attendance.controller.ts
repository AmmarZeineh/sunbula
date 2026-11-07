import { Body, Controller, Get, Param, Post, Put, Query } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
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
  type SaveAttendanceResponseDto,
  type SessionDto,
  type StudentAttendanceEntryDto,
  StudentAttendanceQueryDto,
  type TodaySessionResponseDto,
} from './attendance.dto';
import {
  presentSavedAttendance,
  presentSession,
  presentStudentAttendance,
  presentTodaySession,
} from './attendance.presenter';

/** Sessions and attendance. Every use case asserts its own access rule. */
@Controller()
export class AttendanceController {
  constructor(
    private readonly getTodaySession: GetTodaySessionUseCase,
    private readonly openSession: OpenSessionUseCase,
    private readonly saveAttendance: SaveAttendanceUseCase,
    private readonly listStudentAttendance: ListStudentAttendanceUseCase,
  ) {}

  @Get('circles/:id/sessions/today')
  async today(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
  ): Promise<TodaySessionResponseDto> {
    return presentTodaySession(await this.getTodaySession.execute(actor, params.id));
  }

  @Post('circles/:id/sessions')
  async open(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceCircleParamsDto,
    @Body() body: OpenSessionDto,
  ): Promise<SessionDto> {
    return presentSession(await this.openSession.execute(actor, params.id, body.date));
  }

  @Put('sessions/:id/attendance')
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
  async listForStudent(
    @CurrentActor() actor: Actor,
    @Param() params: AttendanceStudentParamsDto,
    @Query() query: StudentAttendanceQueryDto,
  ): Promise<StudentAttendanceEntryDto[]> {
    const entries = await this.listStudentAttendance.execute(actor, params.id, query.month);
    return entries.map(presentStudentAttendance);
  }
}
