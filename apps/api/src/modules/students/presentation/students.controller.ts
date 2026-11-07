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
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiOneOfResponse } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ApiReissuedInviteResponse } from '../../../shared/presentation/invite.dto';
import { AddGuardianUseCase } from '../application/add-guardian.use-case';
import { CreateStudentUseCase } from '../application/create-student.use-case';
import { DeactivateStudentUseCase } from '../application/deactivate-student.use-case';
import { GetStudentUseCase } from '../application/get-student.use-case';
import { IssueGuardianInviteUseCase } from '../application/issue-guardian-invite.use-case';
import { ListCircleStudentsUseCase } from '../application/list-circle-students.use-case';
import { ListMosqueStudentsUseCase } from '../application/list-mosque-students.use-case';
import { MoveStudentUseCase } from '../application/move-student.use-case';
import { RemoveGuardianUseCase } from '../application/remove-guardian.use-case';
import { RenameStudentUseCase } from '../application/rename-student.use-case';
import {
  AddGuardianDto,
  AddGuardianResponseDto,
  CircleStudentsParamsDto,
  CreateStudentDto,
  CreateStudentResponseDto,
  MosqueStudentsParamsDto,
  MoveStudentDto,
  type ReissuedGuardianInviteDto,
  RenameStudentDto,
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
    private readonly addGuardian: AddGuardianUseCase,
    private readonly removeGuardian: RemoveGuardianUseCase,
    private readonly issueGuardianInvite: IssueGuardianInviteUseCase,
  ) {}

  @Post('circles/:circleId/students')
  @ApiCreatedResponse({ type: CreateStudentResponseDto.Output })
  async create(
    @CurrentActor() actor: Actor,
    @Param() params: CircleStudentsParamsDto,
    @Body() body: CreateStudentDto,
  ): Promise<CreateStudentResponseDto> {
    return presentCreatedStudent(await this.createStudent.execute(actor, params.circleId, body));
  }

  @Get('circles/:circleId/students')
  @ApiOkResponse({ type: [StudentDto.Output] })
  async listInCircle(
    @CurrentActor() actor: Actor,
    @Param() params: CircleStudentsParamsDto,
  ): Promise<StudentDto[]> {
    return (await this.listCircleStudents.execute(actor, params.circleId)).map(presentStudent);
  }

  @Get('mosques/:mosqueId/students')
  @ApiOkResponse({ type: [StudentDto.Output] })
  async listInMosque(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueStudentsParamsDto,
  ): Promise<StudentDto[]> {
    return (await this.listMosqueStudents.execute(actor, params.mosqueId)).map(presentStudent);
  }

  @Get('students/:id')
  @ApiOneOfResponse(HttpStatus.OK, StudentDetailDto.Output, StudentHistoryViewDto.Output)
  async get(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<StudentDetailDto | StudentHistoryViewDto> {
    return presentStudentView(await this.getStudent.execute(actor, params.id));
  }

  @Patch('students/:id')
  @ApiOkResponse({ type: StudentDto.Output })
  async rename(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: RenameStudentDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.renameStudent.execute(actor, params.id, body.fullName));
  }

  @Post('students/:id/move')
  @ApiOkResponse({ type: StudentDto.Output })
  @HttpCode(HttpStatus.OK)
  async move(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
    @Body() body: MoveStudentDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.moveStudent.execute(actor, params.id, body.circleId));
  }

  @Post('students/:id/deactivate')
  @ApiOkResponse({ type: StudentDto.Output })
  @HttpCode(HttpStatus.OK)
  async deactivate(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<StudentDto> {
    return presentStudent(await this.deactivateStudent.execute(actor, params.id));
  }

  @Post('students/:id/guardians')
  @ApiCreatedResponse({ type: AddGuardianResponseDto.Output })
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
