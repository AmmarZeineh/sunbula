import { screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { http, HttpResponse } from 'msw';
import { adminMe, apiError, invite, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const khaled = {
  accountId: '0198f000-0000-7000-8000-00000000d001',
  phone: '+963933222111',
  fullName: 'خالد محمود',
  hasPassword: true,
  roles: [
    {
      role: 'TEACHER',
      circleId: 'c1',
      circleName: 'حلقة الفجر',
      mosqueId: 'm1',
      mosqueName: 'مسجد النور',
      scheduleDays: [0],
    },
    {
      role: 'MANAGER',
      mosqueId: 'm2',
      mosqueName: 'مسجد التقوى',
      activeCircleCount: 1,
      activeStudentCount: 3,
    },
    { role: 'GUARDIAN', studentId: 's1', studentName: 'عمر خالد', mosqueName: 'مسجد الإيمان' },
  ],
};

function signedIn(...handlers: Parameters<typeof server.use>) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  server.use(...handlers, ...signedInHandlers());
}

async function search(phone: string) {
  const user = userEvent.setup();
  renderApp('/accounts');
  await user.type(await screen.findByLabelText('رقم الهاتف'), phone);
  await user.click(screen.getByRole('button', { name: 'بحث' }));
  return user;
}

describe('AccountsPage', () => {
  it('finds an account and lists its roles as lines', async () => {
    let asked: string | null = null;
    signedIn(
      http.get(`${API}/admin/accounts`, ({ request }) => {
        asked = new URL(request.url).searchParams.get('phone');
        return HttpResponse.json(khaled);
      }),
    );
    await search('٠٩٣٣ ٢٢٢ ١١١');
    expect(await screen.findByText('خالد محمود')).toBeInTheDocument();
    expect(asked).toBe('0933222111');
    const roles = screen.getAllByRole('listitem').map((li) => li.textContent);
    expect(roles).toEqual([
      'معلّم في مسجد النور',
      'مدير مسجد التقوى',
      'ولي أمر عمر خالد في مسجد الإيمان',
    ]);
  });

  it('a phone in the address is looked up at once', async () => {
    signedIn(http.get(`${API}/admin/accounts`, () => HttpResponse.json(khaled)));
    renderApp('/accounts?phone=%2B963933222111');
    expect(await screen.findByText('خالد محمود')).toBeInTheDocument();
    expect(screen.getByLabelText('رقم الهاتف')).toHaveValue('+963933222111');
  });

  it('unknown number says no account', async () => {
    signedIn(http.get(`${API}/admin/accounts`, () => apiError(404, 'ACCOUNT_NOT_FOUND')));
    await search('0944000000');
    expect(await screen.findByText('لا يوجد حساب بهذا الرقم.')).toBeInTheDocument();
  });

  it('an invalid number shows under the field', async () => {
    signedIn(http.get(`${API}/admin/accounts`, () => apiError(400, 'INVALID_PHONE')));
    await search('12');
    expect(await screen.findByText('رقم الهاتف غير صحيح.')).toBeInTheDocument();
    expect(screen.getByLabelText('رقم الهاتف')).toHaveAttribute('aria-invalid', 'true');
  });

  it('sends a new code after confirm', async () => {
    let posts = 0;
    signedIn(
      http.get(`${API}/admin/accounts`, () => HttpResponse.json(khaled)),
      http.post(`${API}/admin/accounts/${khaled.accountId}/invite`, () => {
        posts += 1;
        return HttpResponse.json(invite(), { status: 201 });
      }),
    );
    const user = await search('0933222111');
    await user.click(await screen.findByRole('button', { name: 'إرسال رمز جديد' }));
    const confirm = screen.getByRole('dialog', { name: 'إرسال رمز جديد إلى خالد محمود؟' });
    expect(posts).toBe(0);
    await user.click(within(confirm).getByRole('button', { name: 'إرسال رمز جديد' }));
    const sheet = await screen.findByRole('dialog', { name: 'رمز جديد لـخالد محمود' });
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    expect(within(sheet).getByRole('link', { name: 'إرسال عبر واتساب' })).toBeInTheDocument();
    expect(posts).toBe(1);
  });

  it('an admin account shows no button and points to the admins tab', async () => {
    signedIn(
      http.get(`${API}/admin/accounts`, () =>
        HttpResponse.json({ ...khaled, roles: [{ role: 'ADMIN' }, ...khaled.roles] }),
      ),
    );
    await search('0933222111');
    expect(await screen.findByText('مشرف على المنصة')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'إرسال رمز جديد' })).not.toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'فتح المشرفين' })).toHaveAttribute('href', '/admins');
  });

  it('your own account is an admin account too', async () => {
    signedIn(
      http.get(`${API}/admin/accounts`, () => HttpResponse.json({ ...adminMe, hasPassword: true })),
    );
    await search('0944000001');
    expect(await screen.findByText('مشرف على المنصة')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'إرسال رمز جديد' })).not.toBeInTheDocument();
  });
});
