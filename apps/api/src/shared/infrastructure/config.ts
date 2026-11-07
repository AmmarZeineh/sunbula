import { z } from 'zod';

const schema = z.object({
  NODE_ENV: z.string().optional(),
  JWT_SECRET: z.string().min(32),
  INVITE_PEPPER: z.string().min(16),
  APP_DOWNLOAD_URL: z.url(),
  AUTH_THROTTLE_LIMIT: z.coerce.number().int().positive().default(10),
  /** The Firebase service account key (JSON). Unset or empty: pushes are only logged. */
  FIREBASE_SERVICE_ACCOUNT_JSON: z.string().optional(),
  /** `false` stops the periodic outbox dispatch (tests drive OutboxDispatcher.tick directly). */
  OUTBOX_DISPATCH_ENABLED: z.enum(['true', 'false']).default('true'),
});

export interface AppConfig {
  readonly jwtSecret: string;
  readonly invitePepper: string;
  readonly appDownloadUrl: string;
  /** Requests per minute per IP across all /auth/* routes. */
  readonly authThrottleLimit: number;
  /** The Firebase service account key (JSON), or null to log pushes instead of sending them. */
  readonly firebaseServiceAccountJson: string | null;
  /** Whether this instance dispatches the notification outbox every 10 seconds. */
  readonly outboxDispatchEnabled: boolean;
  /** NODE_ENV is `production`. */
  readonly isProduction: boolean;
}

/** Parses and validates the environment; throws at startup when anything is missing or invalid. */
export function loadConfig(env: Record<string, string | undefined> = process.env): AppConfig {
  const parsed = schema.safeParse(env);
  if (!parsed.success) {
    throw new Error(`Invalid configuration:\n${z.prettifyError(parsed.error)}`);
  }
  const c = parsed.data;
  return {
    jwtSecret: c.JWT_SECRET,
    invitePepper: c.INVITE_PEPPER,
    appDownloadUrl: c.APP_DOWNLOAD_URL,
    authThrottleLimit: c.AUTH_THROTTLE_LIMIT,
    firebaseServiceAccountJson: c.FIREBASE_SERVICE_ACCOUNT_JSON || null,
    outboxDispatchEnabled: c.OUTBOX_DISPATCH_ENABLED === 'true',
    isProduction: c.NODE_ENV === 'production',
  };
}

export const APP_CONFIG = Symbol('APP_CONFIG');
