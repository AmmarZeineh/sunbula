import { accountIdParamsSchema, accountLookupQuerySchema, adminAccountSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class AccountLookupQueryDto extends createZodDto(accountLookupQuerySchema) {}
export class AccountIdParamsDto extends createZodDto(accountIdParamsSchema) {}
export class AdminAccountDto extends createZodDto(adminAccountSchema) {}
