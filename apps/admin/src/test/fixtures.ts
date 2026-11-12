import { http, HttpResponse } from 'msw';
import { API } from './server';

export const adminMe = {
  accountId: '0198f000-0000-7000-8000-000000000001',
  phone: '+963944000001',
  fullName: 'Owner',
  roles: [{ role: 'ADMIN' as const }],
};

export const teacherMe = {
  accountId: '0198f000-0000-7000-8000-000000000009',
  phone: '+963944000009',
  fullName: 'Bilal',
  roles: [
    {
      role: 'TEACHER' as const,
      circleId: 'c1',
      circleName: 'حلقة',
      mosqueId: 'm1',
      mosqueName: 'مسجد',
      scheduleDays: [0],
    },
  ],
};

export const apiError = (status: number, code: string) =>
  HttpResponse.json({ error: { code, message: code } }, { status });

/** A signed-in admin: GET /me answers; login and refresh issue tokens. Put overrides before these (msw takes the first match). */
export const signedInHandlers = (me: object = adminMe) => [
  http.get(`${API}/me`, () => HttpResponse.json(me)),
  http.post(`${API}/auth/login`, () =>
    HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' }),
  ),
  http.post(`${API}/auth/refresh`, () =>
    HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' }),
  ),
  http.post(`${API}/auth/logout`, () => new HttpResponse(null, { status: 204 })),
];
