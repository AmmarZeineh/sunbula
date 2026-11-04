import type { INestApplication } from '@nestjs/common';
import { ZodValidationPipe } from 'nestjs-zod';

/** Shared bootstrap for main.ts and the e2e test app so both behave identically. */
export function configureApp(app: INestApplication): void {
  app.setGlobalPrefix('api/v1');
  app.useGlobalPipes(new ZodValidationPipe());
  // HOOK (Task 2): register the global error filter here: app.useGlobalFilters(new ErrorFilter());
}
