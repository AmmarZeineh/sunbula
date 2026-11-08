import {
  addGuardianRequestSchema,
  addGuardianResponseSchema,
  circleStudentsParamsSchema,
  createStudentRequestSchema,
  createdStudentResponseSchema,
  moveStudentRequestSchema,
  mosqueStudentsParamsSchema,
  reactivateStudentRequestSchema,
  renameStudentRequestSchema,
  replayedStudentResponseSchema,
  type ReissuedInviteResponse,
  studentDetailSchema,
  studentGuardianParamsSchema,
  studentHistoryViewSchema,
  studentIdParamsSchema,
  studentSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class StudentIdParamsDto extends createZodDto(studentIdParamsSchema) {}
export class StudentGuardianParamsDto extends createZodDto(studentGuardianParamsSchema) {}
export class CircleStudentsParamsDto extends createZodDto(circleStudentsParamsSchema) {}
export class MosqueStudentsParamsDto extends createZodDto(mosqueStudentsParamsSchema) {}
export class CreateStudentDto extends createZodDto(createStudentRequestSchema) {}
export class RenameStudentDto extends createZodDto(renameStudentRequestSchema) {}
export class MoveStudentDto extends createZodDto(moveStudentRequestSchema) {}
export class ReactivateStudentDto extends createZodDto(reactivateStudentRequestSchema) {}
export class AddGuardianDto extends createZodDto(addGuardianRequestSchema) {}
export class StudentDto extends createZodDto(studentSchema) {}
export class StudentDetailDto extends createZodDto(studentDetailSchema) {}
export class StudentHistoryViewDto extends createZodDto(studentHistoryViewSchema) {}
export class CreatedStudentResponseDto extends createZodDto(createdStudentResponseSchema) {}
export class ReplayedStudentResponseDto extends createZodDto(replayedStudentResponseSchema) {}
export class AddGuardianResponseDto extends createZodDto(addGuardianResponseSchema) {}
export type ReissuedGuardianInviteDto = ReissuedInviteResponse;
