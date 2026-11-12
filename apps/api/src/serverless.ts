import 'reflect-metadata';
import type { IncomingMessage, ServerResponse } from 'node:http';
import { createApp } from './bootstrap';

type RequestListener = (req: IncomingMessage, res: ServerResponse) => void;

let listener: Promise<RequestListener> | null = null;

async function boot(): Promise<RequestListener> {
  const app = await createApp();
  await app.init();
  return app.getHttpAdapter().getInstance() as RequestListener;
}

/**
 * The API as one request handler, for serverless hosting (Vercel): the first request of an
 * instance boots the app, later ones reuse it. Nothing runs between requests there, so the
 * outbox interval stays off (OUTBOX_DISPATCH_ENABLED=false) and an outside scheduler calls
 * POST /internal/outbox/dispatch instead. A failed boot is retried by the next request.
 */
export default async function handler(req: IncomingMessage, res: ServerResponse): Promise<void> {
  listener ??= boot().catch((error: unknown) => {
    listener = null;
    throw error;
  });
  (await listener)(req, res);
}
