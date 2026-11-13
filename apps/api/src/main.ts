import 'reflect-metadata';
import { createApp } from './bootstrap';

async function bootstrap(): Promise<void> {
  const app = await createApp();
  // SIGTERM/SIGINT run the shutdown hooks, e.g. the notification outbox drains its batch.
  app.enableShutdownHooks();
  await app.listen(Number(process.env['PORT'] ?? 3000));
}

void bootstrap();
