import { changePasswordRequestSchema, meResponseSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class ChangePasswordDto extends createZodDto(changePasswordRequestSchema) {}
export class MeResponseDto extends createZodDto(meResponseSchema) {}
