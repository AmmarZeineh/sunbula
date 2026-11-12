import type { IssuedInviteResponse, MosqueResponse } from 'contracts';
import { http, HttpResponse } from 'msw';
import { API } from './server';

/** A phone as the dashboard shows it: Latin digits, isolated left to right (like the app). */
export const shownPhone = (text: string) => `\u2066${text}\u2069`;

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

export const mosque = (overrides: Partial<MosqueResponse> = {}): MosqueResponse => ({
  id: '0198f000-0000-7000-8000-00000000a001',
  name: 'مسجد الإيمان',
  status: 'ACTIVE',
  managerAccountId: '0198f000-0000-7000-8000-00000000b001',
  managerPhone: '+963944123456',
  managerName: 'أحمد خالد',
  managerJoined: true,
  createdAt: '2026-09-03T08:00:00.000Z',
  deactivatedAt: null,
  ...overrides,
});

export const invite = (overrides: Partial<IssuedInviteResponse> = {}): IssuedInviteResponse => ({
  code: 'K7M42Q',
  expiresAt: '2026-11-19T10:00:00.000Z',
  whatsappUrl: 'https://wa.me/963944555777?text=hello',
  message: 'السلام عليكم، رمز الدعوة: K7M42Q',
  ...overrides,
});
