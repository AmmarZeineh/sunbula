import { studentIdParamsSchema, studentProgressSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class ProgressStudentParamsDto extends createZodDto(studentIdParamsSchema) {}
export class StudentProgressDto extends createZodDto(studentProgressSchema) {}
