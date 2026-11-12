import { http, HttpResponse } from 'msw';
import { API, server } from '../../test/server';
import { connectSession } from '../api/client';
import { REFRESH_KEY, Session } from './session';

describe('Session', () => {
  it('the refresh token is in sessionStorage, the access token is not stored', () => {
    const writes = vi.spyOn(Storage.prototype, 'setItem');
    const session = new Session();
    session.signIn({ accessToken: 'access-1', refreshToken: 'refresh-1' });
    expect(sessionStorage.getItem(REFRESH_KEY)).toBe('refresh-1');
    expect(JSON.stringify({ ...sessionStorage })).not.toContain('access-1');
    // Only this tab's storage, never localStorage (which outlives the tab).
    expect(writes.mock.contexts.every((storage) => storage === sessionStorage)).toBe(true);
    writes.mockRestore();
    expect(session.getAccessToken()).toBe('access-1');
  });

  it('refresh swaps the pair; a refused refresh is false', async () => {
    const session = new Session();
    connectSession(session);
    session.signIn({ accessToken: 'a1', refreshToken: 'r1' });
    server.use(
      http.post(`${API}/auth/refresh`, async ({ request }) => {
        const body = (await request.json()) as { refreshToken: string };
        return body.refreshToken === 'r1'
          ? HttpResponse.json({ accessToken: 'a2', refreshToken: 'r2' })
          : HttpResponse.json({ error: { code: 'REFRESH_REUSED', message: 'x' } }, { status: 401 });
      }),
    );
    expect(await session.refresh()).toBe(true);
    expect(session.getAccessToken()).toBe('a2');
    expect(sessionStorage.getItem(REFRESH_KEY)).toBe('r2');
    sessionStorage.setItem(REFRESH_KEY, 'stale');
    expect(await session.refresh()).toBe(false);
  });

  it('sign-out revokes the refresh token, clears it and tells listeners why', async () => {
    const session = new Session();
    connectSession(session);
    session.signIn({ accessToken: 'a1', refreshToken: 'r1' });
    const revoked: unknown[] = [];
    server.use(
      http.post(`${API}/auth/logout`, async ({ request }) => {
        revoked.push(await request.json());
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const reasons: string[] = [];
    session.subscribe((reason) => reasons.push(reason));
    session.signOut('user');
    await vi.waitFor(() => expect(revoked).toEqual([{ refreshToken: 'r1' }]));
    expect(sessionStorage.getItem(REFRESH_KEY)).toBeNull();
    expect(session.getAccessToken()).toBeNull();
    expect(reasons).toEqual(['user']);
  });

  describe('idle', () => {
    beforeEach(() => vi.useFakeTimers());
    afterEach(() => vi.useRealTimers());

    function idleSession() {
      const session = new Session();
      session.signIn({ accessToken: 'a1', refreshToken: 'r1' });
      const reasons: string[] = [];
      session.subscribe((reason) => reasons.push(reason));
      server.use(http.post(`${API}/auth/logout`, () => new HttpResponse(null, { status: 204 })));
      return { session, reasons };
    }

    it('30 minutes idle signs out and calls logout', () => {
      const { session, reasons } = idleSession();
      vi.advanceTimersByTime(30 * 60 * 1000 - 1);
      expect(reasons).toEqual([]);
      vi.advanceTimersByTime(1);
      expect(reasons).toEqual(['idle']);
      expect(session.getAccessToken()).toBeNull();
    });

    it('activity resets the idle timer', () => {
      const { reasons } = idleSession();
      vi.advanceTimersByTime(20 * 60 * 1000);
      document.dispatchEvent(new KeyboardEvent('keydown', { key: 'a' }));
      vi.advanceTimersByTime(20 * 60 * 1000);
      expect(reasons).toEqual([]);
      vi.advanceTimersByTime(10 * 60 * 1000);
      expect(reasons).toEqual(['idle']);
    });

    it('a request counts as activity', () => {
      const { session, reasons } = idleSession();
      vi.advanceTimersByTime(20 * 60 * 1000);
      session.onRequest();
      vi.advanceTimersByTime(20 * 60 * 1000);
      expect(reasons).toEqual([]);
    });
  });
});
