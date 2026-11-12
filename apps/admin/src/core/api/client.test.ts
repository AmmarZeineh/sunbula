import { http, HttpResponse } from 'msw';
import { z } from 'zod';
import { API, server } from '../../test/server';
import { api, connectSession } from './client';
import { ApiError } from './errors';

const okSchema = z.object({ ok: z.boolean() });

function fakeSession(options: { token?: string; refreshes?: boolean[] } = {}) {
  let token = options.token ?? 'token-1';
  const results = [...(options.refreshes ?? [])];
  const calls = { refresh: 0, signOut: [] as (string | undefined)[] };
  connectSession({
    getAccessToken: () => token,
    refresh: async () => {
      calls.refresh += 1;
      const ok = results.shift() ?? false;
      if (ok) token = `token-${calls.refresh + 1}`;
      return ok;
    },
    signOut: (reason) => calls.signOut.push(reason),
    onRequest: () => undefined,
  });
  return calls;
}

describe('api', () => {
  it('adds the bearer token', async () => {
    fakeSession();
    let auth: string | null = null;
    server.use(
      http.get(`${API}/thing`, ({ request }) => {
        auth = request.headers.get('authorization');
        return HttpResponse.json({ ok: true });
      }),
    );
    expect(await api('/thing', { schema: okSchema })).toEqual({ ok: true });
    expect(auth).toBe('Bearer token-1');
  });

  it('refreshes once on 401 and retries', async () => {
    const calls = fakeSession({ refreshes: [true] });
    server.use(
      http.get(`${API}/thing`, ({ request }) =>
        request.headers.get('authorization') === 'Bearer token-2'
          ? HttpResponse.json({ ok: true })
          : HttpResponse.json({ error: { code: 'UNAUTHORIZED', message: 'x' } }, { status: 401 }),
      ),
    );
    expect(await api('/thing', { schema: okSchema })).toEqual({ ok: true });
    expect(calls.refresh).toBe(1);
  });

  it('signs out when the refresh fails', async () => {
    const calls = fakeSession({ refreshes: [false] });
    server.use(
      http.get(`${API}/thing`, () =>
        HttpResponse.json({ error: { code: 'UNAUTHORIZED', message: 'x' } }, { status: 401 }),
      ),
    );
    await expect(api('/thing', { schema: okSchema })).rejects.toMatchObject({
      code: 'SESSION_EXPIRED',
    });
    expect(calls.signOut).toEqual(['expired']);
  });

  it('two requests that both get 401 share one refresh', async () => {
    const calls = fakeSession({ refreshes: [true, true] });
    server.use(
      http.get(`${API}/thing`, ({ request }) =>
        request.headers.get('authorization') === 'Bearer token-2'
          ? HttpResponse.json({ ok: true })
          : HttpResponse.json({ error: { code: 'UNAUTHORIZED', message: 'x' } }, { status: 401 }),
      ),
    );
    await Promise.all([api('/thing', { schema: okSchema }), api('/thing', { schema: okSchema })]);
    expect(calls.refresh).toBe(1);
  });

  it('a response that fails the schema is an ApiError UNEXPECTED', async () => {
    fakeSession();
    server.use(http.get(`${API}/thing`, () => HttpResponse.json({ ok: 'yes' })));
    await expect(api('/thing', { schema: okSchema })).rejects.toMatchObject({
      code: 'UNEXPECTED',
    });
  });

  it("the API's error envelope becomes its code", async () => {
    fakeSession();
    server.use(
      http.post(`${API}/thing`, () =>
        HttpResponse.json({ error: { code: 'OWNER_ADMIN', message: 'x' } }, { status: 403 }),
      ),
    );
    const error = await api('/thing', { method: 'POST', body: {}, schema: okSchema }).catch(
      (e: unknown) => e,
    );
    expect(error).toBeInstanceOf(ApiError);
    expect(error).toMatchObject({ code: 'OWNER_ADMIN', status: 403 });
  });

  it('no network is OFFLINE', async () => {
    fakeSession();
    server.use(http.get(`${API}/thing`, () => HttpResponse.error()));
    await expect(api('/thing', { schema: okSchema })).rejects.toMatchObject({ code: 'OFFLINE' });
  });

  it('204 resolves without a body', async () => {
    fakeSession();
    let sent: unknown;
    server.use(
      http.post(`${API}/thing`, async ({ request }) => {
        sent = await request.json();
        return new HttpResponse(null, { status: 204 });
      }),
    );
    await expect(
      api('/thing', { method: 'POST', body: { a: 1 }, schema: z.undefined() }),
    ).resolves.toBeUndefined();
    expect(sent).toEqual({ a: 1 });
  });
});
