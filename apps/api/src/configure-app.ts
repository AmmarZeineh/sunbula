import type { INestApplication } from '@nestjs/common';
import { ZodValidationPipe } from 'nestjs-zod';
import { DomainErrorFilter } from './shared/presentation/error.filter';
import { FallbackErrorFilter } from './shared/presentation/fallback-error.filter';
import { ValidationErrorFilter } from './shared/presentation/validation-error.filter';

/** Shared bootstrap for main.ts and the e2e test app so both behave identically. */
export function configureApp(app: INestApplication): void {
  app.setGlobalPrefix('api/v1');
  app.useGlobalPipes(new ZodValidationPipe());
  // Nest tries the filter registered last first, so the catch-all comes first.
  app.useGlobalFilters(
    new FallbackErrorFilter(),
    new DomainErrorFilter(),
    new ValidationErrorFilter(),
  );
}
