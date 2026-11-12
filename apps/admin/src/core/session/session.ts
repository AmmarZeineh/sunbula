import { tokenPairResponseSchema, type TokenPairResponse } from 'contracts';
import { z } from 'zod';
import { api, connectSession, type SessionPort } from '../api/client';
import { ApiError } from '../api/errors';

export type RefreshOutcome = 'ok' | 'offline' | 'refused';
export type SignOutReason = 'expired' | 'idle' | 'user' | 'not_admin';
type Listener = (reason: SignOutReason) => void;

/** Survives a reload, dies with the tab (spec §8: no session left on a shared computer). */
export const REFRESH_KEY = 'sunbula.admin.refresh';
export const IDLE_MS = 30 * 60 * 1000;
const ACTIVITY_EVENTS = ['pointerdown', 'keydown'] as const;

function readRefresh(): string | null {
  try {
    return sessionStorage.getItem(REFRESH_KEY);
  } catch {
    return null;
  }
}

function writeRefresh(token: string | null): void {
  try {
    if (token === null) sessionStorage.removeItem(REFRESH_KEY);
    else sessionStorage.setItem(REFRESH_KEY, token);
  } catch {
    // Storage blocked: the session lasts until reload.
  }
}

/**
 * The signed-in admin's tokens. The access token lives only in memory; the refresh token in
 * this tab's sessionStorage. Thirty minutes without a click, a key or a request signs out.
 */
export class Session implements SessionPort {
  private accessToken: string | null = null;
  private idleTimer: ReturnType<typeof setTimeout> | null = null;
  private refreshing: Promise<RefreshOutcome> | null = null;
  private readonly listeners = new Set<Listener>();
  private readonly onActivity = () => this.resetIdle();

  getAccessToken(): string | null {
    return this.accessToken;
  }

  /** A refresh token from before a reload: the session may be restorable. */
  hasStoredSession(): boolean {
    return readRefresh() !== null;
  }

  signIn(pair: TokenPairResponse): void {
    this.accessToken = pair.accessToken;
    writeRefresh(pair.refreshToken);
    if (this.idleTimer === null) {
      for (const event of ACTIVITY_EVENTS) document.addEventListener(event, this.onActivity);
    }
    this.resetIdle();
  }

  /** One refresh at a time: refresh tokens rotate, and reusing one revokes the whole family. */
  async refresh(): Promise<boolean> {
    return (await this.restore()) === 'ok';
  }

  /**
   * A refresh that says why it failed: `offline` keeps the stored token, so the session can be
   * restored once the connection is back; `refused` means it is over.
   */
  restore(): Promise<RefreshOutcome> {
    this.refreshing ??= this.rotate().finally(() => {
      this.refreshing = null;
    });
    return this.refreshing;
  }

  signOut(reason: SignOutReason = 'user'): void {
    const refreshToken = readRefresh();
    this.accessToken = null;
    writeRefresh(null);
    this.stopIdle();
    if (refreshToken !== null) {
      // Best effort: the token dies with the tab anyway.
      api('/auth/logout', {
        method: 'POST',
        body: { refreshToken },
        schema: z.undefined(),
        anonymous: true,
      }).catch(() => undefined);
    }
    for (const listener of this.listeners) listener(reason);
  }

  subscribe(listener: Listener): () => void {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  }

  /** The API client calls this on every request: working counts as activity. */
  onRequest(): void {
    if (this.idleTimer !== null) this.resetIdle();
  }

  private async rotate(): Promise<RefreshOutcome> {
    const refreshToken = readRefresh();
    if (refreshToken === null) return 'refused';
    try {
      const pair = await api('/auth/refresh', {
        method: 'POST',
        body: { refreshToken },
        schema: tokenPairResponseSchema,
        anonymous: true,
      });
      this.signIn(pair);
      return 'ok';
    } catch (error) {
      return error instanceof ApiError && error.code === 'OFFLINE' ? 'offline' : 'refused';
    }
  }

  private resetIdle(): void {
    if (this.idleTimer !== null) clearTimeout(this.idleTimer);
    this.idleTimer = setTimeout(() => this.signOut('idle'), IDLE_MS);
  }

  private stopIdle(): void {
    if (this.idleTimer === null) return;
    clearTimeout(this.idleTimer);
    this.idleTimer = null;
    for (const event of ACTIVITY_EVENTS) document.removeEventListener(event, this.onActivity);
  }
}

/** A new session, connected to the API client: what the app (and each test) starts with. */
export function startSession(): Session {
  const session = new Session();
  connectSession(session);
  return session;
}
