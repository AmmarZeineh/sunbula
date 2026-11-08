import {
  correctRecitationRequestSchema,
  listRecitationsQuerySchema,
  recitationIdParamsSchema,
  recitationPageSchema,
  recitationSchema,
  studentIdParamsSchema,
  submitRecitationRequestSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class RecitationParamsDto extends createZodDto(recitationIdParamsSchema) {}
export class RecitationStudentParamsDto extends createZodDto(studentIdParamsSchema) {}
export class SubmitRecitationDto extends createZodDto(submitRecitationRequestSchema) {}
export class CorrectRecitationDto extends createZodDto(correctRecitationRequestSchema) {}
export class ListRecitationsQueryDto extends createZodDto(listRecitationsQuerySchema) {}
export class RecitationDto extends createZodDto(recitationSchema) {}
export class RecitationPageDto extends createZodDto(recitationPageSchema) {}
