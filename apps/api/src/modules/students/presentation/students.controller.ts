import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Res,
} from '@nestjs/common';
import { ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import type { Actor } from '../../../shared/application/actor';
import { ApiDiscriminatedResponse, ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { setIdempotentStatus } from '../../../shared/presentation/idempotency';
import { ApiReissuedInviteResponse } from '../../../shared/presentation/invite.dto';
import { AddGuardianUseCase } from '../application/add-guardian.use-case';
import { CreateStudentUseCase } from '../application/create-student.use-case';
import { DeactivateStudentUseCase } from '../application/deactivate-student.use-case';
import { GetStudentUseCase } from '../application/get-student.use-case';
import { IssueGuardianInviteUseCase } from '../application/issue-guardian-invite.use-case';
import { ListCircleStudentsUseCase } from '../application/list-circle-students.use-case';
import { ListMosqueStudentsUseCase } from '../application/list-mosque-students.use-case';
import { MoveStudentUseCase } from '../application/move-student.use-case';
import { ReactivateStudentUseCase } from '../application/reactivate-student.use-case';
import { RemoveGuardianUseCase } from '../application/remove-guardian.use-case';
import { RenameStudentUseCase } from '../application/rename-student.use-case';
import {
  AddGuardianDto,
  AddGuardianResponseDto,
  CircleStudentsParamsDto,
  CreateStudentDto,
  CreatedStudentResponseDto,
  MosqueStudentsParamsDto,
  MoveStudentDto,
  ReactivateStudentDto,
  type ReissuedGuardianInviteDto,
  RenameStudentDto,
  ReplayedStudentResponseDto,
  StudentDetailDto,
  StudentDto,
  StudentGuardianParamsDto,
  StudentHistoryViewDto,
  StudentIdParamsDto,
} from './students.dto';
import {
  presentAddedGuardian,
  presentCreatedStudent,
  presentReissuedInvite,
  presentStudent,
  presentStudentDetail,
  presentStudentView,
} from './student.presenter';

/** Students and their guardians. Every use case asserts its own access rule. */
@ApiTags('students')
@ApiBearerAuth('bearer')
@Controller()
export class StudentsController {
  constructor(
    private readonly createStudent: CreateStudentUseCase,
    private readonly listCircleStudents: ListCircleStudentsUseCase,
    private readonly listMosqueStudents: ListMosqueStudentsUseCase,
    private readonly getStudent: GetStudentUseCase,
    private readonly renameStudent: RenameStudentUseCase,
    private readonly moveStudent: MoveStudentUseCase,
    private readonly deactivateStudent: DeactivateStudentUseCase,
    private readonly reactivateStudent: ReactivateStudentUseCase,
    private readonly addGuardian: AddGuardianUseCase,
    private readonly removeGuardian: RemoveGuardianUseCase,
    private readonly issueGuardianInvite: IssueGuardianInviteUseCase,
  ) {}

  @Post('circles/:circleId/students')
  @ApiResponseBody(HttpStatus.CREATED, CreatedStudentResponseDto, 'Created (`replayed: false`).')
  @ApiResponseBody(
    HttpStatus.OK,
    ReplayedStudentResponseDto,
    'A retry with the same idempotencyKey (`replayed: true`): the first student, and only the ' +
      'guardian numbers, since invite codes are shown once. Keys do not expire; a retry by an ' +
      "actor who no longer gets the student's current view is 403 NOT_ALLOWED.",
  )
  async create(
    @CurrentActor() actor: Actor,
    @Param() params: CircleStudentsParamsDto,
    @Body() body: CreateStudentDto,
    @Res({ passthrough: true }) response: Response,
  ): Promise<CreatedStudentResponseDto | ReplayedStudentResponseDto> {
    const result = await this.createStudent.execute(actor, params.circleId, body);
    setIdempotentStatus(response, result.created);
    return presentCreatedStudent(result);
  }

  @Get('circles/:circleId/students')
  @ApiResponseBody(HttpStatus.OK, [StudentDto])
  async listInCircle(
    @CurrentActor() actor: Actor,
    @Param() params: CircleStudentsParamsDto,
  ): Promise<StudentDto[]> {
    return (await this.listCircleStudents.execute(actor, params.circleId)).map(presentStudent);
  }

  @Get('mosques/:mosqueId/students')
  @ApiResponseBody(HttpStatus.OK, [StudentDto])
  async listInMosque(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueStudentsParamsDto,
  ): Promise<StudentDto[]> {
    return (await this.listMosqueStudents.execute(actor, params.mosqueId)).map(presentStudent);
  }

  @Get('students/:id')
  @ApiDiscriminatedResponse(HttpStatus.OK, 'view', {
    current: StudentDetailDto,
    history: StudentHistoryViewDto,
  })
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<StudentDetailDto | StudentHistoryViewDto> {
    return presentStudentView(await this.getStudent.execute(actor, params.id));
  }

  @Patch('students/:id')
  @ApiResponseBody(HttpStatus.OK, StudentDto)
  async rename(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: RenameStudentDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.renameStudent.execute(actor, params.id, body.fullName));
  }

  @Post('students/:id/move')
  @ApiResponseBody(HttpStatus.OK, StudentDto)
  @HttpCode(HttpStatus.OK)
  async move(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: MoveStudentDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.moveStudent.execute(actor, params.id, body.circleId));
  }

  @Post('students/:id/deactivate')
  @ApiResponseBody(HttpStatus.OK, StudentDto)
  @HttpCode(HttpStatus.OK)
  async deactivate(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.deactivateStudent.execute(actor, params.id));
  }

  /** A deactivated student, back in an active circle of its last mosque (manager only). */
  @Post('students/:id/reactivate')
  @ApiResponseBody(HttpStatus.OK, StudentDetailDto)
  @HttpCode(HttpStatus.OK)
  async reactivate(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: ReactivateStudentDto,
  ): Promise<StudentDetailDto> {
    return presentStudentDetail(
      await this.reactivateStudent.execute(actor, params.id, body.circleId),
    );
  }

  @Post('students/:id/guardians')
  @ApiResponseBody(HttpStatus.CREATED, AddGuardianResponseDto)
  async addGuardianTo(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: AddGuardianDto,
  ): Promise<AddGuardianResponseDto> {
    return presentAddedGuardian(await this.addGuardian.execute(actor, params.id, body));
  }

  @Delete('students/:id/guardians/:accountId')
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  async removeGuardianFrom(
    @CurrentActor() actor: Actor,
    @Param() params: StudentGuardianParamsDto,
  ): Promise<void> {
    await this.removeGuardian.execute(actor, params.id, params.accountId);
  }

  @Post('students/:id/guardians/:accountId/invite')
  @ApiReissuedInviteResponse()
  async inviteGuardian(
    @CurrentActor() actor: Actor,
    @Param() params: StudentGuardianParamsDto,
  ): Promise<ReissuedGuardianInviteDto> {
    return presentReissuedInvite(
      await this.issueGuardianInvite.execute(actor, params.id, params.accountId),
    );
  }
}
