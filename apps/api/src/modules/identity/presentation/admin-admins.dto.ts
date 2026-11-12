import {
  accountIdParamsSchema,
  addAdminRequestSchema,
  addAdminResponseSchema,
  adminSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class AdminDto extends createZodDto(adminSchema) {}
export class AddAdminDto extends createZodDto(addAdminRequestSchema) {}
export class AddAdminResponseDto extends createZodDto(addAdminResponseSchema) {}
export class AdminIdParamsDto extends createZodDto(accountIdParamsSchema) {}
