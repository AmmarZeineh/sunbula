import {
  createPaperHistoryRequestSchema,
  createPaperHistoryResponseSchema,
  paperHistoryEntryIdParamsSchema,
  paperHistoryEntrySchema,
  studentIdParamsSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class PaperHistoryStudentParamsDto extends createZodDto(studentIdParamsSchema) {}
export class PaperHistoryEntryParamsDto extends createZodDto(paperHistoryEntryIdParamsSchema) {}
export class CreatePaperHistoryDto extends createZodDto(createPaperHistoryRequestSchema) {}
export class CreatePaperHistoryResponseDto extends createZodDto(createPaperHistoryResponseSchema) {}
export class PaperHistoryEntryDto extends createZodDto(paperHistoryEntrySchema) {}
