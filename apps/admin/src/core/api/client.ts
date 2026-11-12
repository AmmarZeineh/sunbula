import type { z } from 'zod';
import { ApiError } from './errors';

/** What the client needs from the session (core/session implements it). */
export interface SessionPort {
  getAccessToken(): string | null;
  /** Gets a new access token with the refresh token; false when that is no longer possible. */
  refresh(): Promise<boolean>;
  signOut(reason?: 'expired' | 'idle' | 'user' | 'not_admin'): void;
  /** Every request counts as activity for the idle sign-out. */
  onRequest(): void;
}

const signedOut: SessionPort = {
  getAccessToken: () => null,
  refresh: async () => false,
  signOut: () => undefined,
  onRequest: () => undefined,
};

let session: SessionPort = signedOut;
let refreshing: Promise<boolean> | null = null;

export function connectSession(port: SessionPort): void {
  session = port;
  refreshing = null;
}

export interface RequestOptions<T> {
  method?: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
  body?: unknown;
  /** Parses the answer; `z.undefined()` for 204. */
  schema: z.ZodType<T>;
  /** For sign-in and redeem: no token, no refresh on 401. */
  anonymous?: boolean;
}

/** One refresh at a time: requests that get 401 together wait for the same one. */
function refreshOnce(): Promise<boolean> {
  refreshing ??= session.refresh().finally(() => {
    refreshing = null;
  });
  return refreshing;
}

async function send(path: string, options: RequestOptions<unknown>): Promise<Response> {
  const headers: Record<string, string> = { accept: 'application/json' };
  const token = options.anonymous ? null : session.getAccessToken();
  if (token) headers.authorization = `Bearer ${token}`;
  if (options.body !== undefined) headers['content-type'] = 'application/json';
  session.onRequest();
  try {
    return await fetch(`/api/v1${path}`, {
      method: options.method ?? 'GET',
      headers,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
    });
  } catch {
    throw new ApiError('OFFLINE', 0);
  }
}

async function failure(response: Response): Promise<ApiError> {
  const body: unknown = await response.json().catch(() => null);
  const error = (body as { error?: { code?: unknown; message?: unknown } } | null)?.error;
  return typeof error?.code === 'string'
    ? new ApiError(error.code, response.status, String(error.message ?? error.code))
    : new ApiError('UNEXPECTED', response.status);
}

/** Calls `/api/v1{path}` and parses the answer with `schema`; throws ApiError. */
export async function api<T>(path: string, options: RequestOptions<T>): Promise<T> {
  let response = await send(path, options);
  if (response.status === 401 && !options.anonymous) {
    if (!(await refreshOnce())) {
      session.signOut('expired');
      throw new ApiError('SESSION_EXPIRED', 401);
    }
    response = await send(path, options);
  }
  if (!response.ok) throw await failure(response);
  const body: unknown =
    response.status === 204 ? undefined : await response.json().catch(() => null);
  const parsed = options.schema.safeParse(body);
  if (!parsed.success) throw new ApiError('UNEXPECTED', response.status, parsed.error.message);
  return parsed.data;
}
