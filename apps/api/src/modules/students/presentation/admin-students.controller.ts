import { Controller, Get, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { AdminCreateTransferCodeUseCase } from '../application/admin-create-transfer-code.use-case';
import { AdminListMosqueStudentsUseCase } from '../application/admin-list-mosque-students.use-case';
import { AdminMosqueIdParamsDto, AdminMosqueStudentDto } from './admin-students.dto';
import { StudentIdParamsDto } from './students.dto';
import { TransferCodeDto } from './transfers.dto';

/**
 * Platform admin: releases the students of a deactivated mosque, whose manager no longer can.
 * Every use case asserts the admin rule.
 */
@ApiTags('admin-students')
@ApiBearerAuth('bearer')
@Controller('admin')
export class AdminStudentsController {
  constructor(
    private readonly listMosqueStudents: AdminListMosqueStudentsUseCase,
    private readonly createTransferCode: AdminCreateTransferCodeUseCase,
  ) {}

  @Get('mosques/:id/students')
  @ApiResponseBody(HttpStatus.OK, [AdminMosqueStudentDto])
  async listInMosque(
    @CurrentActor() actor: Actor,
    @Param() params: AdminMosqueIdParamsDto,
  ): Promise<AdminMosqueStudentDto[]> {
    const students = await this.listMosqueStudents.execute(actor, params.id);
    return students.map((s) => ({ id: s.id, fullName: s.fullName, status: s.status }));
  }

  @Post('students/:id/transfer-codes')
  @ApiResponseBody(HttpStatus.CREATED, TransferCodeDto)
  async createCode(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<TransferCodeDto> {
    const created = await this.createTransferCode.execute(actor, params.id);
    return { code: created.code, expiresAt: created.expiresAt.toISOString() };
  }
}
