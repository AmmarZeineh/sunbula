import {
  mosqueIdParamsSchema,
  mosqueOverviewQuerySchema,
  mosqueOverviewSchema,
  needsAttentionSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class DashboardMosqueParamsDto extends createZodDto(mosqueIdParamsSchema) {}
export class MosqueOverviewQueryDto extends createZodDto(mosqueOverviewQuerySchema) {}
export class MosqueOverviewDto extends createZodDto(mosqueOverviewSchema) {}
export class NeedsAttentionDto extends createZodDto(needsAttentionSchema) {}
