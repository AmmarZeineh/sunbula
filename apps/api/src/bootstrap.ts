import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { AppModule } from './app.module';
import { configureApp, configureHttpServer } from './configure-app';

/** The API as main.ts (a server) and serverless.ts (a request handler) both run it. */
export async function createApp(): Promise<NestExpressApplication> {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  configureApp(app);
  configureHttpServer(app);
  return app;
}
