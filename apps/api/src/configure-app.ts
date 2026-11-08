import type { INestApplication } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { ZodValidationPipe } from 'nestjs-zod';
import { APP_CONFIG, type AppConfig } from './shared/infrastructure/config';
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

/**
 * Settings of the running HTTP server that come from the configuration, for main.ts and the e2e
 * test app (the OpenAPI build has no configuration): which X-Forwarded-For entry is the client
 * IP the auth throttle counts (TRUST_PROXY).
 */
export function configureHttpServer(app: NestExpressApplication): void {
  app.set('trust proxy', app.get<AppConfig>(APP_CONFIG).trustProxy);
}
