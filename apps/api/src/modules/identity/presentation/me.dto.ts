import { changePasswordRequestSchema, meResponseSchema, updateMeRequestSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class ChangePasswordDto extends createZodDto(changePasswordRequestSchema) {}
export class UpdateMeDto extends createZodDto(updateMeRequestSchema) {}
export class MeResponseDto extends createZodDto(meResponseSchema) {}
