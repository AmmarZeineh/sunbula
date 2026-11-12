import type { MosqueResponse } from 'contracts';
import { screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { delay, http, HttpResponse } from 'msw';
import { mosque, shownPhone, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const three = [
  mosque(),
  mosque({
    id: '0198f000-0000-7000-8000-00000000a002',
    name: 'مسجد النور',
    managerName: null,
    managerPhone: '+963933222111',
    managerJoined: false,
  }),
  mosque({
    id: '0198f000-0000-7000-8000-00000000a003',
    name: 'مسجد الرحمن',
    managerName: 'محمود سعيد',
    managerPhone: '+963955444333',
    status: 'DEACTIVATED',
    deactivatedAt: '2026-11-01T08:00:00.000Z',
  }),
];

function signedIn(mosques: MosqueResponse[] = three) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  server.use(
    http.get(`${API}/admin/mosques`, () => HttpResponse.json(mosques)),
    ...signedInHandlers(),
  );
}

const card = (name: string) => screen.getByRole('link', { name: new RegExp(name) });

describe('MosquesPage', () => {
  it('cards show manager, phone and status', async () => {
    signedIn();
    renderApp('/mosques');
    expect(await screen.findByText('مسجد الإيمان')).toBeInTheDocument();
    expect(screen.getByText('٣ مساجد، ٢ مفعّلة')).toBeInTheDocument();
    expect(within(card('مسجد الإيمان')).getByText('مفعّل')).toBeInTheDocument();
    expect(card('مسجد الإيمان')).toHaveTextContent(
      `المدير: أحمد خالد · ${shownPhone('0944 123 456')}`,
    );
    expect(within(card('مسجد النور')).getByText('بانتظار المدير')).toBeInTheDocument();
    expect(card('مسجد النور')).toHaveTextContent(
      `المدير: ${shownPhone('0933 222 111')} · لم يدخل بعد`,
    );
    expect(within(card('مسجد الرحمن')).getByText('موقوف')).toBeInTheDocument();
    expect(card('مسجد الرحمن')).toHaveAttribute(
      'href',
      '/mosques/0198f000-0000-7000-8000-00000000a003',
    );
  });

  it('search filters by mosque name and by phone, Arabic digits included', async () => {
    signedIn();
    const user = userEvent.setup();
    renderApp('/mosques');
    const search = await screen.findByLabelText('ابحث باسم المسجد أو رقم المدير');
    await user.type(search, 'النور');
    expect(screen.getAllByRole('link', { name: /مسجد/ })).toHaveLength(1);
    expect(card('مسجد النور')).toBeInTheDocument();
    await user.clear(search);
    await user.type(search, '٠٩٥٥ ٤٤٤');
    expect(screen.getAllByRole('link', { name: /مسجد/ })).toHaveLength(1);
    expect(card('مسجد الرحمن')).toBeInTheDocument();
    await user.clear(search);
    await user.type(search, 'لا يوجد');
    expect(screen.getByText('لا نتائج لهذا البحث.')).toBeInTheDocument();
  });

  it('empty list shows the empty state', async () => {
    signedIn([]);
    renderApp('/mosques');
    expect(await screen.findByText('لا توجد مساجد بعد. أضف أول مسجد.')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: '+ إضافة مسجد' })).toBeInTheDocument();
  });

  it('loading shows shimmer', async () => {
    sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
    server.use(
      http.get(`${API}/admin/mosques`, async () => {
        await delay('infinite');
        return HttpResponse.json([]);
      }),
      ...signedInHandlers(),
    );
    renderApp('/mosques');
    expect(await screen.findByRole('status', { name: 'جارٍ التحميل' })).toBeInTheDocument();
  });

  it('offline shows the failure view with retry', async () => {
    sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
    let calls = 0;
    server.use(
      http.get(`${API}/admin/mosques`, () => {
        calls += 1;
        return calls === 1 ? HttpResponse.error() : HttpResponse.json(three);
      }),
      ...signedInHandlers(),
    );
    const user = userEvent.setup();
    renderApp('/mosques');
    expect(
      await screen.findByText('لا يوجد اتصال بالإنترنت. تحقّق منه ثم حاول مرة أخرى.'),
    ).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: 'إعادة المحاولة' }));
    expect(await screen.findByText('مسجد الإيمان')).toBeInTheDocument();
  });

  it('the header switches between the tabs and signs out', async () => {
    signedIn();
    const user = userEvent.setup();
    const { location } = renderApp('/mosques');
    await screen.findByText('مسجد الإيمان');
    expect(screen.getByRole('button', { name: 'المساجد' })).toHaveAttribute('aria-current', 'page');
    await user.click(screen.getByRole('button', { name: 'خروج' }));
    expect(await screen.findByRole('button', { name: 'دخول' })).toBeInTheDocument();
    expect(location.pathname).toBe('/sign-in');
  });
});
