import type { AdminResponse } from 'contracts';
import { screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { delay, http, HttpResponse } from 'msw';
import { adminMe, apiError, invite, shownPhone, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const owner: AdminResponse = {
  accountId: '0198f000-0000-7000-8000-00000000e001',
  phone: '+963944000100',
  fullName: 'المالك',
  hasPassword: true,
  isOwner: true,
};
const me: AdminResponse = {
  accountId: adminMe.accountId,
  phone: adminMe.phone,
  fullName: 'أنا المشرف',
  hasPassword: true,
  isOwner: false,
};
const waiting: AdminResponse = {
  accountId: '0198f000-0000-7000-8000-00000000e003',
  phone: '+963944000103',
  fullName: 'سامي',
  hasPassword: false,
  isOwner: false,
};
const other: AdminResponse = {
  accountId: '0198f000-0000-7000-8000-00000000e004',
  phone: '+963944000104',
  fullName: 'ليلى',
  hasPassword: true,
  isOwner: false,
};

function signedIn(...handlers: Parameters<typeof server.use>) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  let list = [owner, me, waiting, other];
  server.use(
    ...handlers,
    http.get(`${API}/admin/admins`, () => HttpResponse.json(list)),
    http.post(`${API}/admin/admins/:id/revoke`, ({ params }) => {
      list = list.filter((a) => a.accountId !== params.id);
      return new HttpResponse(null, { status: 204 });
    }),
    ...signedInHandlers(),
  );
}

const card = (name: string) => screen.getByRole('article', { name });

describe('AdminsPage', () => {
  it('lists admins with the owner first and marked', async () => {
    signedIn();
    renderApp('/admins');
    expect(await screen.findByText('المالك')).toBeInTheDocument();
    const names = screen.getAllByRole('article').map((a) => a.getAttribute('aria-label'));
    expect(names).toEqual(['المالك', 'أنا المشرف', 'سامي', 'ليلى']);
    expect(within(card('المالك')).getByText('المشرف المالك')).toBeInTheDocument();
    expect(within(card('أنا المشرف')).getByText('أنت')).toBeInTheDocument();
    expect(within(card('ليلى')).getByText(shownPhone('0944 000 104'))).toBeInTheDocument();
  });

  it('waiting for first sign-in shows for an admin without a password', async () => {
    signedIn();
    renderApp('/admins');
    await screen.findByText('سامي');
    expect(within(card('سامي')).getByText('بانتظار أول دخول')).toBeInTheDocument();
    expect(within(card('ليلى')).queryByText('بانتظار أول دخول')).not.toBeInTheDocument();
  });

  it('add shows the code; ALREADY_ADMIN says so', async () => {
    const added: AdminResponse = {
      accountId: '0198f000-0000-7000-8000-00000000e009',
      phone: '+963944000109',
      fullName: 'نور',
      hasPassword: false,
      isOwner: false,
    };
    let sent: unknown;
    let already = false;
    signedIn(
      http.post(`${API}/admin/admins`, async ({ request }) => {
        sent = await request.json();
        return already
          ? apiError(409, 'ALREADY_ADMIN')
          : HttpResponse.json({ admin: added, invite: invite() }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp('/admins');
    await user.click(await screen.findByRole('button', { name: '+ إضافة مشرف' }));
    let sheet = screen.getByRole('dialog', { name: 'إضافة مشرف' });
    await user.type(within(sheet).getByLabelText('الاسم'), 'نور');
    await user.type(within(sheet).getByLabelText('رقم الهاتف'), '٠٩٤٤ ٠٠٠ ١٠٩');
    await user.click(within(sheet).getByRole('button', { name: 'إضافة المشرف' }));
    sheet = await screen.findByRole('dialog', { name: 'أُضيف نور' });
    expect(sent).toEqual({ fullName: 'نور', phone: '0944000109' });
    expect(within(sheet).getByText('K7M-42Q')).toBeInTheDocument();
    expect(screen.getByRole('article', { name: 'نور' })).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));
    await user.click(within(sheet).getByRole('button', { name: 'إغلاق' }));

    already = true;
    await user.click(screen.getByRole('button', { name: '+ إضافة مشرف' }));
    sheet = screen.getByRole('dialog', { name: 'إضافة مشرف' });
    await user.type(within(sheet).getByLabelText('الاسم'), 'ليلى');
    await user.type(within(sheet).getByLabelText('رقم الهاتف'), '0944000104');
    await user.click(within(sheet).getByRole('button', { name: 'إضافة المشرف' }));
    expect(await within(sheet).findByText('هذا الرقم لمشرف من قبل.')).toBeInTheDocument();
  });

  it('no remove or new-code button for the owner or for yourself', async () => {
    signedIn();
    renderApp('/admins');
    await screen.findByText('المالك');
    for (const name of ['المالك', 'أنا المشرف']) {
      expect(within(card(name)).queryByRole('button')).not.toBeInTheDocument();
    }
    for (const name of ['سامي', 'ليلى']) {
      expect(within(card(name)).getByRole('button', { name: 'رمز جديد' })).toBeInTheDocument();
      expect(within(card(name)).getByRole('button', { name: 'إزالة' })).toBeInTheDocument();
    }
  });

  it('remove asks, then the admin is gone', async () => {
    signedIn();
    const user = userEvent.setup();
    renderApp('/admins');
    await screen.findByText('ليلى');
    await user.click(within(card('ليلى')).getByRole('button', { name: 'إزالة' }));
    const sheet = screen.getByRole('dialog', { name: 'إزالة ليلى من المشرفين؟' });
    expect(screen.getByRole('article', { name: 'ليلى' })).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'إزالة' }));
    expect(await screen.findByText('أُزيل ليلى من المشرفين.')).toBeInTheDocument();
    expect(screen.queryByRole('article', { name: 'ليلى' })).not.toBeInTheDocument();
  });

  it('two clicks on new code issue one', async () => {
    let posts = 0;
    signedIn(
      http.post(`${API}/admin/admins/${waiting.accountId}/invite`, async () => {
        posts += 1;
        await delay(50);
        return HttpResponse.json(invite(), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp('/admins');
    await screen.findByText('سامي');
    await user.click(within(card('سامي')).getByRole('button', { name: 'رمز جديد' }));
    const confirm = screen.getByRole('dialog', { name: 'إرسال رمز جديد إلى سامي؟' });
    await user.dblClick(within(confirm).getByRole('button', { name: 'إرسال رمز جديد' }));
    expect(await screen.findByRole('dialog', { name: 'رمز جديد لـسامي' })).toBeInTheDocument();
    expect(posts).toBe(1);
  });

  it('OWNER_ADMIN from the server is explained', async () => {
    signedIn(
      http.post(`${API}/admin/admins/${other.accountId}/revoke`, () =>
        apiError(403, 'OWNER_ADMIN'),
      ),
    );
    const user = userEvent.setup();
    renderApp('/admins');
    await screen.findByText('ليلى');
    await user.click(within(card('ليلى')).getByRole('button', { name: 'إزالة' }));
    await user.click(within(screen.getByRole('dialog')).getByRole('button', { name: 'إزالة' }));
    expect(await screen.findByText('المشرف المالك يُدار من الخادم فقط.')).toBeInTheDocument();
  });
});
