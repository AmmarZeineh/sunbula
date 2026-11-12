import { screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useSearchParams } from 'react-router';
import { delay, http, HttpResponse } from 'msw';
import { apiError, signedInHandlers, teacherMe } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const landing = { path: '/mosques', element: <p>صفحة المساجد</p> };

async function signIn(phone = '0944 000 001', password = 'secret-pass') {
  const user = userEvent.setup();
  await user.type(await screen.findByLabelText('رقم الهاتف'), phone);
  await user.type(screen.getByLabelText('كلمة المرور'), password);
  await user.click(screen.getByRole('button', { name: 'دخول' }));
  return user;
}

describe('SignInPage', () => {
  it('signs in an admin and lands on the mosques', async () => {
    let sent: unknown;
    server.use(
      http.post(`${API}/auth/login`, async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' });
      }),
      ...signedInHandlers(),
    );
    const { location } = renderApp('/sign-in', { extraRoutes: [landing] });
    await signIn('٠٩٤٤ ٠٠٠ ٠٠١');
    expect(await screen.findByText('صفحة المساجد')).toBeInTheDocument();
    expect(location.pathname).toBe('/mosques');
    expect(sent).toEqual({ phone: '0944000001', password: 'secret-pass' });
  });

  it('a non-admin is signed out with a message', async () => {
    const loggedOut: unknown[] = [];
    server.use(
      http.post(`${API}/auth/logout`, async ({ request }) => {
        loggedOut.push(await request.json());
        return new HttpResponse(null, { status: 204 });
      }),
      ...signedInHandlers(teacherMe),
    );
    const { session } = renderApp('/sign-in', { extraRoutes: [landing] });
    await signIn();
    expect(await screen.findByText('هذا الحساب ليس حساب مشرف على المنصة.')).toBeInTheDocument();
    expect(screen.queryByText('صفحة المساجد')).not.toBeInTheDocument();
    expect(session.getAccessToken()).toBeNull();
    await waitFor(() => expect(loggedOut).toHaveLength(1));
  });

  it("wrong password shows the API's message under the form", async () => {
    server.use(http.post(`${API}/auth/login`, () => apiError(401, 'INVALID_CREDENTIALS')));
    renderApp('/sign-in');
    await signIn();
    expect(await screen.findByRole('alert')).toHaveTextContent(
      'رقم الهاتف أو كلمة المرور غير صحيح.',
    );
  });

  it('an invalid phone shows under the phone field', async () => {
    server.use(http.post(`${API}/auth/login`, () => apiError(400, 'INVALID_PHONE')));
    renderApp('/sign-in');
    await signIn('123');
    expect(await screen.findByText('رقم الهاتف غير صحيح.')).toBeInTheDocument();
    expect(screen.getByLabelText('رقم الهاتف')).toHaveAttribute('aria-invalid', 'true');
  });

  it('the button is busy while signing in', async () => {
    server.use(
      http.post(`${API}/auth/login`, async () => {
        await delay('infinite');
        return HttpResponse.json({});
      }),
    );
    renderApp('/sign-in');
    await signIn();
    expect(screen.getByRole('button', { name: 'دخول' })).toBeDisabled();
  });

  it('a protected page without a session goes to sign-in', async () => {
    const { location } = renderApp('/mosques', { extraRoutes: [landing] });
    expect(await screen.findByRole('button', { name: 'دخول' })).toBeInTheDocument();
    expect(location.pathname).toBe('/sign-in');
  });

  it('a reload keeps the session (the refresh token in this tab)', async () => {
    server.use(...signedInHandlers());
    sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
    renderApp('/mosques', { extraRoutes: [landing] });
    expect(await screen.findByText('صفحة المساجد')).toBeInTheDocument();
  });

  it('empty fields are caught before sending', async () => {
    const user = userEvent.setup();
    renderApp('/sign-in');
    await user.click(await screen.findByRole('button', { name: 'دخول' }));
    expect(screen.getByLabelText('رقم الهاتف')).toHaveAttribute('aria-invalid', 'true');
    expect(screen.getByLabelText('كلمة المرور')).toHaveAttribute('aria-invalid', 'true');
  });

  it('a double click signs in once', async () => {
    let logins = 0;
    server.use(
      http.post(`${API}/auth/login`, async () => {
        logins += 1;
        await delay(50);
        return HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' });
      }),
      ...signedInHandlers(),
    );
    const user = userEvent.setup();
    renderApp('/sign-in', { extraRoutes: [landing] });
    await user.type(await screen.findByLabelText('رقم الهاتف'), '0944000001');
    await user.type(screen.getByLabelText('كلمة المرور'), 'secret-pass');
    await user.dblClick(screen.getByRole('button', { name: 'دخول' }));
    expect(await screen.findByText('صفحة المساجد')).toBeInTheDocument();
    expect(logins).toBe(1);
  });

  it('after sign-in the admin lands on the page they asked for, query included', async () => {
    server.use(...signedInHandlers());
    const asked = { path: '/asked', element: <SearchEcho /> };
    renderApp('/asked?phone=%2B963933222111', { extraRoutes: [asked] });
    await signIn();
    expect(await screen.findByText('phone=+963933222111')).toBeInTheDocument();
  });

  it('a reload while offline keeps the session and offers a retry', async () => {
    let refreshes = 0;
    server.use(
      http.post(`${API}/auth/refresh`, () => {
        refreshes += 1;
        return refreshes === 1
          ? HttpResponse.error()
          : HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' });
      }),
      ...signedInHandlers(),
    );
    sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
    const user = userEvent.setup();
    renderApp('/mosques', { extraRoutes: [landing] });
    expect(
      await screen.findByText('لا يوجد اتصال بالإنترنت. تحقّق منه ثم حاول مرة أخرى.'),
    ).toBeInTheDocument();
    expect(sessionStorage.getItem('sunbula.admin.refresh')).toBe('refresh');
    await user.click(screen.getByRole('button', { name: 'إعادة المحاولة' }));
    expect(await screen.findByText('صفحة المساجد')).toBeInTheDocument();
  });
});

function SearchEcho() {
  const [params] = useSearchParams();
  return <p>{`phone=${params.get('phone') ?? ''}`}</p>;
}
