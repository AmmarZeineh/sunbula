import { screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { delay, http, HttpResponse } from 'msw';
import { apiError, invite, mosque, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const iman = mosque();
const path = `/mosques/${iman.id}`;
const at = (suffix = '') => `${API}/admin/mosques/${iman.id}${suffix}`;

function signedIn(...handlers: Parameters<typeof server.use>) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  server.use(
    ...handlers,
    http.get(at('/students'), () => HttpResponse.json([])),
    http.get(`${API}/admin/mosques`, () => HttpResponse.json([iman])),
    ...signedInHandlers(),
  );
}

async function open(action: string) {
  const user = userEvent.setup();
  renderApp(path);
  await user.click(await screen.findByRole('button', { name: action }));
  return user;
}

describe('MosquePage', () => {
  it('shows the manager, the status and when it was added', async () => {
    signedIn();
    renderApp(path);
    expect(await screen.findByRole('heading', { name: 'مسجد الإيمان' })).toBeInTheDocument();
    expect(screen.getByText('أُضيف في ٣ أيلول ٢٠٢٦')).toBeInTheDocument();
    expect(screen.getByText('المدير: أحمد خالد')).toBeInTheDocument();
    expect(screen.getByText('مفعّل')).toBeInTheDocument();
  });

  it('rename after confirm', async () => {
    let sent: unknown;
    signedIn(
      http.patch(at(), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ ...iman, name: 'مسجد الإيمان الكبير' });
      }),
    );
    const user = await open('تعديل اسم المسجد');
    const sheet = screen.getByRole('dialog', { name: 'تعديل اسم المسجد' });
    const field = within(sheet).getByLabelText('اسم المسجد');
    expect(field).toHaveValue('مسجد الإيمان');
    await user.clear(field);
    await user.type(field, 'مسجد الإيمان الكبير');
    await user.click(within(sheet).getByRole('button', { name: 'حفظ' }));
    expect(await screen.findByRole('heading', { name: 'مسجد الإيمان الكبير' })).toBeInTheDocument();
    expect(sent).toEqual({ name: 'مسجد الإيمان الكبير' });
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('new code for the manager shows the code sheet', async () => {
    let posts = 0;
    signedIn(
      http.post(at('/manager/invite'), () => {
        posts += 1;
        return HttpResponse.json(invite(), { status: 201 });
      }),
    );
    const user = await open('إرسال رمز جديد للمدير');
    expect(posts).toBe(0);
    await user.click(
      within(screen.getByRole('dialog')).getByRole('button', { name: 'إرسال رمز جديد' }),
    );
    const sheet = await screen.findByRole('dialog', { name: 'رمز جديد لمدير مسجد الإيمان' });
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    expect(posts).toBe(1);
  });

  it('a double click issues one code', async () => {
    let posts = 0;
    signedIn(
      http.post(at('/manager/invite'), async () => {
        posts += 1;
        await delay('infinite');
        return HttpResponse.json(invite(), { status: 201 });
      }),
    );
    const user = await open('إرسال رمز جديد للمدير');
    await user.dblClick(
      within(screen.getByRole('dialog')).getByRole('button', { name: 'إرسال رمز جديد' }),
    );
    expect(posts).toBe(1);
  });

  it('ACCOUNT_ALREADY_ACTIVE explains the manager already has a password and points to the accounts tab', async () => {
    signedIn(http.post(at('/manager/invite'), () => apiError(409, 'ACCOUNT_ALREADY_ACTIVE')));
    const user = await open('إرسال رمز جديد للمدير');
    const sheet = screen.getByRole('dialog');
    await user.click(within(sheet).getByRole('button', { name: 'إرسال رمز جديد' }));
    expect(
      await within(sheet).findByText(
        'لهذا الحساب كلمة مرور من قبل. أرسل له رمزًا جديدًا من تبويب الحسابات.',
      ),
    ).toBeInTheDocument();
    expect(within(sheet).getByRole('link', { name: 'فتح الحسابات' })).toHaveAttribute(
      'href',
      '/accounts?phone=%2B963944123456',
    );
  });

  it('change manager shows a code when one is returned, and a plain success when not', async () => {
    const replaced = {
      ...iman,
      managerName: 'سامر',
      managerPhone: '+963944999888',
      managerJoined: false,
    };
    let withCode = true;
    let sent: unknown;
    signedIn(
      http.put(at('/manager'), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json(
          withCode
            ? { mosque: replaced, invite: invite() }
            : { mosque: { ...replaced, managerJoined: true } },
        );
      }),
    );
    const user = await open('تغيير المدير');
    let sheet = screen.getByRole('dialog', { name: 'تغيير المدير' });
    await user.type(within(sheet).getByLabelText('اسم المدير الجديد'), 'سامر');
    await user.type(within(sheet).getByLabelText('رقم هاتف المدير الجديد'), '0944 999 888');
    await user.click(within(sheet).getByRole('button', { name: 'تغيير المدير' }));
    sheet = await screen.findByRole('dialog', { name: 'تغيّر مدير مسجد الإيمان' });
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    expect(sent).toEqual({ managerName: 'سامر', managerPhone: '0944999888' });
    expect(screen.getByText('المدير: سامر')).toBeInTheDocument();
    expect(screen.getByText('بانتظار المدير')).toBeInTheDocument();

    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    withCode = false;
    await user.click(screen.getByRole('button', { name: 'تغيير المدير' }));
    sheet = screen.getByRole('dialog', { name: 'تغيير المدير' });
    await user.type(within(sheet).getByLabelText('اسم المدير الجديد'), 'سامر');
    await user.type(within(sheet).getByLabelText('رقم هاتف المدير الجديد'), '0944999888');
    await user.click(within(sheet).getByRole('button', { name: 'تغيير المدير' }));
    expect(
      await screen.findByText('تغيّر المدير. له حساب من قبل، فيدخل بكلمة مروره.'),
    ).toBeInTheDocument();
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('deactivate asks, then shows موقوف', async () => {
    let posts = 0;
    signedIn(
      http.post(at('/deactivate'), () => {
        posts += 1;
        return HttpResponse.json({
          ...iman,
          status: 'DEACTIVATED',
          deactivatedAt: '2026-11-12T08:00:00.000Z',
        });
      }),
    );
    const user = await open('إيقاف المسجد');
    const sheet = screen.getByRole('dialog', { name: 'إيقاف مسجد الإيمان؟' });
    expect(posts).toBe(0);
    await user.click(within(sheet).getByRole('button', { name: 'إيقاف المسجد' }));
    expect(await screen.findByText('موقوف')).toBeInTheDocument();
    expect(screen.getByText('منذ ١٢ تشرين الثاني ٢٠٢٦')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'إعادة تفعيل المسجد' })).toBeInTheDocument();
    expect(posts).toBe(1);
  });

  it('reactivate asks, then shows مفعّل', async () => {
    const off = {
      ...iman,
      status: 'DEACTIVATED' as const,
      deactivatedAt: '2026-11-01T08:00:00.000Z',
    };
    sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
    server.use(
      http.post(at('/reactivate'), () =>
        HttpResponse.json({ ...off, status: 'ACTIVE', deactivatedAt: null }),
      ),
      http.get(at('/students'), () => HttpResponse.json([])),
      http.get(`${API}/admin/mosques`, () => HttpResponse.json([off])),
      ...signedInHandlers(),
    );
    const user = await open('إعادة تفعيل المسجد');
    const sheet = screen.getByRole('dialog', { name: 'إعادة تفعيل مسجد الإيمان؟' });
    await user.click(within(sheet).getByRole('button', { name: 'إعادة التفعيل' }));
    expect(await screen.findByText('مفعّل')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'إيقاف المسجد' })).toBeInTheDocument();
  });

  it('a server failure shows a snackbar and keeps the sheet', async () => {
    signedIn(http.post(at('/deactivate'), () => apiError(500, 'INTERNAL_ERROR')));
    const user = await open('إيقاف المسجد');
    await user.click(
      within(screen.getByRole('dialog')).getByRole('button', { name: 'إيقاف المسجد' }),
    );
    expect(await screen.findByText('حدث خطأ في الخادم. حاول لاحقًا.')).toBeInTheDocument();
    expect(screen.getByRole('dialog')).toBeInTheDocument();
  });

  it('an unknown mosque says so', async () => {
    signedIn();
    renderApp('/mosques/0198f000-0000-7000-8000-00000000ffff');
    expect(await screen.findByText('المسجد غير موجود.')).toBeInTheDocument();
  });
});
