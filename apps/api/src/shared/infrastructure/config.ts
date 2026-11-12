import { z } from 'zod';

const schema = z.object({
  NODE_ENV: z.string().optional(),
  JWT_SECRET: z.string().min(32),
  INVITE_PEPPER: z.string().min(16),
  AUTH_THROTTLE_LIMIT: z.coerce.number().int().positive().default(10),
  AUTH_PHONE_THROTTLE_LIMIT: z.coerce.number().int().positive().default(5),
  /** `true`, `false` or the number of proxy hops in front of the API (Express `trust proxy`). */
  TRUST_PROXY: z
    .string()
    .regex(/^(true|false|\d+)$/, 'Expected true, false or a number of proxy hops')
    .default('false'),
  /** How long one interactive transaction may run before Prisma rolls it back. */
  DB_TX_TIMEOUT_MS: z.coerce.number().int().positive().default(15_000),
  /** How long a transaction may wait for a database connection before giving up. */
  DB_TX_MAX_WAIT_MS: z.coerce.number().int().positive().default(5_000),
  /** The Firebase service account key (JSON). Unset or empty: pushes are only logged. */
  FIREBASE_SERVICE_ACCOUNT_JSON: z.string().optional(),
  /** `false` stops the periodic outbox dispatch (tests drive OutboxDispatcher.tick directly). */
  OUTBOX_DISPATCH_ENABLED: z.enum(['true', 'false']).default('true'),
  /**
   * Enables POST /internal/outbox/dispatch for an outside scheduler (serverless hosting has no
   * long-running process for the interval). Unset or empty: the route does not exist.
   */
  OUTBOX_DISPATCH_SECRET: z.union([z.literal(''), z.string().min(32)]).optional(),
});

export interface AppConfig {
  readonly jwtSecret: string;
  readonly invitePepper: string;
  /**
   * Requests per minute per client IP across POST /auth/login and /auth/redeem (refresh and
   * logout are not throttled); also the per-account budget of transfer code redeems.
   */
  readonly authThrottleLimit: number;
  /**
   * Requests per minute per phone number across POST /auth/login and /auth/redeem, and per
   * account for POST /me/password.
   */
  readonly authPhoneThrottleLimit: number;
  /**
   * Express `trust proxy`: false (default) uses the socket address as the client IP; a number of
   * hops or true reads it from X-Forwarded-For, as set by the proxies in front of the API.
   */
  readonly trustProxy: boolean | number;
  /**
   * Interactive transactions (every @Transactional use case): the most time one may run, and
   * wait for a connection, in milliseconds. Exceeding either answers 503 TRY_AGAIN.
   */
  readonly dbTransactionTimeoutMs: number;
  readonly dbTransactionMaxWaitMs: number;
  /** The Firebase service account key (JSON), or null to log pushes instead of sending them. */
  readonly firebaseServiceAccountJson: string | null;
  /** Whether this instance dispatches the notification outbox every 10 seconds. */
  readonly outboxDispatchEnabled: boolean;
  /** The Bearer secret of POST /internal/outbox/dispatch, or null when that route is off. */
  readonly outboxDispatchSecret: string | null;
  /** NODE_ENV is `production`. */
  readonly isProduction: boolean;
}

function parseTrustProxy(raw: string): boolean | number {
  if (raw === 'true') return true;
  if (raw === 'false') return false;
  return Number(raw);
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
    authThrottleLimit: c.AUTH_THROTTLE_LIMIT,
    authPhoneThrottleLimit: c.AUTH_PHONE_THROTTLE_LIMIT,
    trustProxy: parseTrustProxy(c.TRUST_PROXY),
    dbTransactionTimeoutMs: c.DB_TX_TIMEOUT_MS,
    dbTransactionMaxWaitMs: c.DB_TX_MAX_WAIT_MS,
    firebaseServiceAccountJson: c.FIREBASE_SERVICE_ACCOUNT_JSON || null,
    outboxDispatchEnabled: c.OUTBOX_DISPATCH_ENABLED === 'true',
    outboxDispatchSecret: c.OUTBOX_DISPATCH_SECRET || null,
    isProduction: c.NODE_ENV === 'production',
  };
}

export const APP_CONFIG = Symbol('APP_CONFIG');
