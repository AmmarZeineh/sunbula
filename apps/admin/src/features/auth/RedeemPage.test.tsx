import { screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { http, HttpResponse } from 'msw';
import { apiError, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const landing = { path: '/mosques', element: <p>صفحة المساجد</p> };

async function redeem(password = 'long-enough') {
  const user = userEvent.setup();
  await user.type(await screen.findByLabelText('رقم الهاتف'), '0944 000 003');
  await user.type(screen.getByLabelText('رمز الدعوة'), 'K7M42Q');
  await user.type(screen.getByLabelText('كلمة مرور جديدة'), password);
  await user.click(screen.getByRole('button', { name: 'متابعة' }));
}

describe('RedeemPage', () => {
  it('is reached from sign-in', async () => {
    const user = userEvent.setup();
    renderApp('/sign-in');
    await user.click(await screen.findByRole('link', { name: 'لدي رمز دعوة' }));
    expect(await screen.findByLabelText('رمز الدعوة')).toBeInTheDocument();
  });

  it('phone, code and a new password sign in', async () => {
    let sent: unknown;
    server.use(
      ...signedInHandlers(),
      http.post(`${API}/auth/redeem`, async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ accessToken: 'access', refreshToken: 'refresh' });
      }),
    );
    renderApp('/redeem', { extraRoutes: [landing] });
    await redeem();
    expect(await screen.findByText('صفحة المساجد')).toBeInTheDocument();
    expect(sent).toEqual({ phone: '0944000003', code: 'K7M42Q', password: 'long-enough' });
  });

  it('a short password shows under the password field, without asking the API', async () => {
    renderApp('/redeem');
    await redeem('short');
    expect(await screen.findByText('كلمة المرور ٨ أحرف على الأقل.')).toBeInTheDocument();
    expect(screen.getByLabelText('كلمة مرور جديدة')).toHaveAttribute('aria-invalid', 'true');
  });

  it('an expired code says so under the code field', async () => {
    server.use(http.post(`${API}/auth/redeem`, () => apiError(400, 'INVITE_EXPIRED')));
    renderApp('/redeem');
    await redeem();
    expect(await screen.findByText('انتهت صلاحية الدعوة. اطلب دعوة جديدة.')).toBeInTheDocument();
    expect(screen.getByLabelText('رمز الدعوة')).toHaveAttribute('aria-invalid', 'true');
  });

  it('empty fields are caught before sending', async () => {
    const user = userEvent.setup();
    renderApp('/redeem');
    await user.click(await screen.findByRole('button', { name: 'متابعة' }));
    expect(screen.getByLabelText('رقم الهاتف')).toHaveAttribute('aria-invalid', 'true');
    expect(screen.getByLabelText('رمز الدعوة')).toHaveAttribute('aria-invalid', 'true');
    expect(screen.getByLabelText('كلمة مرور جديدة')).toHaveAttribute('aria-invalid', 'true');
  });
});
