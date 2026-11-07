import {
  assignTeacherRequestSchema,
  circleIdParamsSchema,
  circleSchema,
  circleWithInviteResponseSchema,
  createCircleRequestSchema,
  issuedInviteSchema,
  listCirclesQuerySchema,
  mosqueCirclesParamsSchema,
  updateCircleRequestSchema,
  type ReissuedInviteResponse,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class CircleIdParamsDto extends createZodDto(circleIdParamsSchema) {}
export class MosqueCirclesParamsDto extends createZodDto(mosqueCirclesParamsSchema) {}
export class ListCirclesQueryDto extends createZodDto(listCirclesQuerySchema) {}
export class CreateCircleDto extends createZodDto(createCircleRequestSchema) {}
export class UpdateCircleDto extends createZodDto(updateCircleRequestSchema) {}
export class AssignTeacherDto extends createZodDto(assignTeacherRequestSchema) {}
export class CircleDto extends createZodDto(circleSchema) {}
export class CircleWithInviteDto extends createZodDto(circleWithInviteResponseSchema) {}
export class TeacherInviteDto extends createZodDto(issuedInviteSchema) {}
export type ReissuedTeacherInviteDto = ReissuedInviteResponse;
