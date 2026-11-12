import { screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { http, HttpResponse } from 'msw';
import { apiError, mosque, signedInHandlers } from '../../test/fixtures';
import { renderApp } from '../../test/render';
import { API, server } from '../../test/server';

const off = mosque({
  name: 'مسجد الرحمن',
  status: 'DEACTIVATED',
  deactivatedAt: '2026-11-01T08:00:00.000Z',
});
const ahmad = {
  id: '0198f000-0000-7000-8000-00000000c001',
  fullName: 'أحمد يوسف',
  status: 'ACTIVE',
};
const students = [
  ahmad,
  { id: '0198f000-0000-7000-8000-00000000c002', fullName: 'سارة محمد', status: 'INACTIVE' },
];

function signedIn(list: unknown[], ...handlers: Parameters<typeof server.use>) {
  sessionStorage.setItem('sunbula.admin.refresh', 'refresh');
  server.use(
    ...handlers,
    http.get(`${API}/admin/mosques/${off.id}/students`, () => HttpResponse.json(students)),
    http.get(`${API}/admin/mosques`, () => HttpResponse.json(list)),
    ...signedInHandlers(),
  );
}

describe('DeactivatedStudents', () => {
  it('only a deactivated mosque lists its students', async () => {
    signedIn([{ ...off, status: 'ACTIVE', deactivatedAt: null }]);
    const { unmount } = renderApp(`/mosques/${off.id}`);
    expect(await screen.findByRole('heading', { name: 'مسجد الرحمن' })).toBeInTheDocument();
    expect(screen.queryByText('طلاب المسجد')).not.toBeInTheDocument();
    unmount();

    signedIn([off]);
    renderApp(`/mosques/${off.id}`);
    expect(await screen.findByText('أحمد يوسف')).toBeInTheDocument();
    expect(screen.getByText('طلاب المسجد')).toBeInTheDocument();
    expect(screen.getAllByRole('button', { name: /رمز نقل/ })).toHaveLength(2);
  });

  it('transfer code shows the code with copy and its expiry', async () => {
    let posts = 0;
    signedIn(
      [off],
      http.post(`${API}/admin/students/${ahmad.id}/transfer-codes`, () => {
        posts += 1;
        return HttpResponse.json(
          { code: 'T7K9M2QR', expiresAt: '2026-11-19T10:00:00.000Z' },
          { status: 201 },
        );
      }),
    );
    const user = userEvent.setup();
    renderApp(`/mosques/${off.id}`);
    await user.click(await screen.findByRole('button', { name: 'رمز نقل: أحمد يوسف' }));
    const sheet = await screen.findByRole('dialog', { name: 'رمز النقل' });
    expect(within(sheet).getByText('انقل أحمد يوسف إلى مسجد آخر')).toBeInTheDocument();
    expect(within(sheet).getByText('T7K9-M2QR')).toBeInTheDocument();
    expect(within(sheet).getByText('صالح حتى ١٩ تشرين الثاني ٢٠٢٦')).toBeInTheDocument();
    await user.click(within(sheet).getByRole('button', { name: 'نسخ الرمز' }));
    expect(await navigator.clipboard.readText()).toBe('T7K9M2QR');
    expect(await screen.findByText('نُسخ الرمز')).toBeInTheDocument();
    expect(posts).toBe(1);
  });

  it('MOSQUE_ACTIVE (reactivated meanwhile) says so and refreshes the page', async () => {
    let list = [off];
    signedIn(
      [],
      http.get(`${API}/admin/mosques`, () => HttpResponse.json(list)),
      http.post(`${API}/admin/students/${ahmad.id}/transfer-codes`, () => {
        list = [{ ...off, status: 'ACTIVE', deactivatedAt: null }];
        return apiError(409, 'MOSQUE_ACTIVE');
      }),
    );
    const user = userEvent.setup();
    renderApp(`/mosques/${off.id}`);
    await user.click(await screen.findByRole('button', { name: 'رمز نقل: أحمد يوسف' }));
    expect(
      await screen.findByText('المسجد مفعّل، ومديره هو من يصدر رمز النقل.'),
    ).toBeInTheDocument();
    expect(await screen.findByText('مفعّل')).toBeInTheDocument();
    expect(screen.queryByText('طلاب المسجد')).not.toBeInTheDocument();
  });
});
