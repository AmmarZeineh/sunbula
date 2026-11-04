import { z } from 'zod';

const schema = z.object({
  JWT_SECRET: z.string().min(32),
  INVITE_PEPPER: z.string().min(16),
  APP_DOWNLOAD_URL: z.url(),
  AUTH_THROTTLE_LIMIT: z.coerce.number().int().positive().default(10),
});

export interface AppConfig {
  readonly jwtSecret: string;
  readonly invitePepper: string;
  readonly appDownloadUrl: string;
  /** Requests per minute per IP across all /auth/* routes. */
  readonly authThrottleLimit: number;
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
  };
}

export const APP_CONFIG = Symbol('APP_CONFIG');
