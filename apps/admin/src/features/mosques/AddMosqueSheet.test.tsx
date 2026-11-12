import { act, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { delay, http, HttpResponse } from 'msw';
import { apiError, invite, mosque, shownPhone, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const added = mosque({
  id: '0198f000-0000-7000-8000-00000000a009',
  name: 'مسجد التقوى',
  managerName: 'يوسف العلي',
  managerPhone: '+963944555777',
  managerJoined: false,
});

function signedIn(create: Parameters<typeof http.post>[1]) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  let list = [mosque()];
  server.use(
    http.get(`${API}/admin/mosques`, () => HttpResponse.json(list)),
    http.post(`${API}/admin/mosques`, async (info) => {
      const response = await create(info);
      if (response instanceof Response && response.ok) list = [...list, added];
      return response;
    }),
    ...signedInHandlers(),
  );
}

async function fillAndAdd(user = userEvent.setup()) {
  await user.click(await screen.findByRole('button', { name: '+ إضافة مسجد' }));
  const sheet = screen.getByRole('dialog', { name: 'إضافة مسجد' });
  await user.type(within(sheet).getByLabelText('اسم المسجد'), 'مسجد التقوى');
  await user.type(within(sheet).getByLabelText('اسم المدير'), 'يوسف العلي');
  await user.type(within(sheet).getByLabelText('رقم هاتف المدير'), '٠٩٤٤ ٥٥٥ ٧٧٧');
  await user.click(within(sheet).getByRole('button', { name: 'إضافة المسجد' }));
  return user;
}

describe('AddMosqueSheet', () => {
  it('adds and shows the code with WhatsApp and copy', async () => {
    let sent: unknown;
    signedIn(async ({ request }) => {
      sent = await request.json();
      return HttpResponse.json({ mosque: added, invite: invite() }, { status: 201 });
    });
    renderApp('/mosques');
    const user = await fillAndAdd();
    const sheet = await screen.findByRole('dialog', { name: 'أُضيف مسجد التقوى' });
    expect(sent).toEqual({
      name: 'مسجد التقوى',
      managerName: 'يوسف العلي',
      managerPhone: '0944555777',
    });
    expect(
      within(sheet).getByText(`أرسل رمز الدعوة إلى يوسف العلي (${shownPhone('0944 555 777')})`),
    ).toBeInTheDocument();
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    expect(within(sheet).getByRole('link', { name: 'إرسال عبر واتساب' })).toHaveAttribute(
      'href',
      'https://wa.me/963944555777?text=hello',
    );
    await user.click(within(sheet).getByRole('button', { name: 'نسخ الرسالة' }));
    expect(await navigator.clipboard.readText()).toBe('السلام عليكم، رمز الدعوة: K7M42Q');
    expect(await screen.findByText('نُسخت الرسالة')).toBeInTheDocument();
    expect(await screen.findByText('مسجد التقوى', { selector: 'h3' })).toBeInTheDocument();
  });

  it('the add button is disabled while the request runs', async () => {
    let posts = 0;
    signedIn(async () => {
      posts += 1;
      await delay('infinite');
      return HttpResponse.json({});
    });
    renderApp('/mosques');
    const user = await fillAndAdd();
    const button = screen.getByRole('button', { name: 'إضافة المسجد' });
    expect(button).toBeDisabled();
    await user.click(button);
    expect(posts).toBe(1);
  });

  it('INVALID_PHONE shows under the phone field', async () => {
    signedIn(() => apiError(400, 'INVALID_PHONE'));
    renderApp('/mosques');
    await fillAndAdd();
    expect(await screen.findByText('رقم الهاتف غير صحيح.')).toBeInTheDocument();
    expect(screen.getByLabelText('رقم هاتف المدير')).toHaveAttribute('aria-invalid', 'true');
  });

  it('an empty name is caught before sending', async () => {
    let posts = 0;
    signedIn(() => {
      posts += 1;
      return HttpResponse.json({});
    });
    const user = userEvent.setup();
    renderApp('/mosques');
    await user.click(await screen.findByRole('button', { name: '+ إضافة مسجد' }));
    await user.click(screen.getByRole('button', { name: 'إضافة المسجد' }));
    expect(screen.getByLabelText('اسم المسجد')).toHaveAttribute('aria-invalid', 'true');
    expect(posts).toBe(0);
  });

  it('closing after the code asks first', async () => {
    signedIn(() => HttpResponse.json({ mosque: added, invite: invite() }, { status: 201 }));
    renderApp('/mosques');
    const user = await fillAndAdd();
    const sheet = await screen.findByRole('dialog', { name: 'أُضيف مسجد التقوى' });
    await user.keyboard('{Escape}');
    expect(within(sheet).getByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'رجوع' }));
    expect(screen.getByRole('dialog', { name: 'أُضيف مسجد التقوى' })).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('a manager who already has a password gets no code', async () => {
    signedIn(() =>
      HttpResponse.json({ mosque: { ...added, managerJoined: true } }, { status: 201 }),
    );
    renderApp('/mosques');
    await fillAndAdd();
    expect(
      await screen.findByText('أُضيف مسجد التقوى. للمدير حساب من قبل، فيدخل بكلمة مروره.'),
    ).toBeInTheDocument();
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('browser Back while the code is shown asks first and keeps it', async () => {
    signedIn(() => HttpResponse.json({ mosque: added, invite: invite() }, { status: 201 }));
    renderApp('/mosques');
    const user = await fillAndAdd();
    const sheet = await screen.findByRole('dialog', { name: 'أُضيف مسجد التقوى' });
    act(() => window.history.back());
    expect(await within(sheet).findByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toBeInTheDocument();
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('leaving the page while the code is shown asks the browser to confirm', async () => {
    signedIn(() => HttpResponse.json({ mosque: added, invite: invite() }, { status: 201 }));
    renderApp('/mosques');
    await fillAndAdd();
    await screen.findByRole('dialog', { name: 'أُضيف مسجد التقوى' });
    const leaving = new Event('beforeunload', { cancelable: true });
    window.dispatchEvent(leaving);
    expect(leaving.defaultPrevented).toBe(true);
  });
});
