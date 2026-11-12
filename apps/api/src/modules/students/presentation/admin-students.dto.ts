import { adminMosqueStudentSchema, mosqueIdParamsSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class AdminMosqueIdParamsDto extends createZodDto(mosqueIdParamsSchema) {}
export class AdminMosqueStudentDto extends createZodDto(adminMosqueStudentSchema) {}
