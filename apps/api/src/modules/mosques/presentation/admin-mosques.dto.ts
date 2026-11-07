import {
  assignManagerRequestSchema,
  createMosqueRequestSchema,
  issuedInviteSchema,
  mosqueIdParamsSchema,
  mosqueSchema,
  mosqueWithInviteResponseSchema,
  renameMosqueRequestSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class MosqueIdParamsDto extends createZodDto(mosqueIdParamsSchema) {}
export class CreateMosqueDto extends createZodDto(createMosqueRequestSchema) {}
export class RenameMosqueDto extends createZodDto(renameMosqueRequestSchema) {}
export class AssignManagerDto extends createZodDto(assignManagerRequestSchema) {}
export class MosqueDto extends createZodDto(mosqueSchema) {}
export class MosqueWithInviteDto extends createZodDto(mosqueWithInviteResponseSchema) {}
export class IssuedInviteDto extends createZodDto(issuedInviteSchema) {}
