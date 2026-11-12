import { expect, test, type APIRequestContext, type Page } from '@playwright/test';

const API = 'http://localhost:3000/api/v1';
const ownerPhone = process.env.E2E_ADMIN_PHONE ?? '';
const ownerPassword = process.env.E2E_ADMIN_PASSWORD ?? '';

/** Fresh Syrian mobile numbers every run (+9639<kind><7 digits>), so runs never collide. */
const run = String(Date.now() % 10_000_000).padStart(7, '0');
const phone = (kind: 3 | 4 | 5 | 6) => `+9639${kind}${run}`;
const local = (e164: string) => `0${e164.slice(4)}`;

const managerPhone = phone(3);
const guardianPhone = phone(4);
const adminPhone = phone(5);
const teacherPhone = phone(6);
// Sixty characters: long names must wrap, never push the page sideways.
const mosqueName = `مسجد الاختبار ${run} `.padEnd(60, 'ـ');
const studentName = `طالب ${run}`;
const newAdminName = `مشرف ${run}`;

async function codeIn(page: Page): Promise<string> {
  const text = await page.getByRole('dialog').locator('[dir="ltr"]').first().innerText();
  return text.replace('-', '');
}

async function closeCodeSheet(page: Page) {
  const sheet = page.getByRole('dialog');
  await sheet.getByRole('button', { name: 'إغلاق' }).click();
  await expect(sheet.getByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toBeVisible();
  await sheet.getByRole('button', { name: 'إغلاق' }).click();
  await expect(page.getByRole('dialog')).toHaveCount(0);
}

async function noSidewaysScroll(page: Page, name: string) {
  for (const viewport of [
    { width: 1280, height: 800 },
    { width: 390, height: 844 },
  ]) {
    await page.setViewportSize(viewport);
    const overflow = await page.evaluate(
      () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
    );
    expect(overflow, `${name} at ${viewport.width}px scrolls sideways`).toBeLessThanOrEqual(0);
    await page.screenshot({ path: `test-results/${name}-${viewport.width}.png`, fullPage: true });
  }
  await page.setViewportSize({ width: 1280, height: 800 });
}

/** The manager redeems the code from the UI and seeds one circle with one student. */
async function seedStudent(request: APIRequestContext, mosqueId: string, code: string) {
  const redeemed = await request.post(`${API}/auth/redeem`, {
    data: { phone: managerPhone, code, password: `manager-${run}` },
  });
  expect(redeemed.ok()).toBe(true);
  const { accessToken } = (await redeemed.json()) as { accessToken: string };
  const headers = { authorization: `Bearer ${accessToken}` };
  const circle = await request.post(`${API}/mosques/${mosqueId}/circles`, {
    headers,
    data: {
      name: 'حلقة الاختبار',
      teacherPhone,
      teacherName: 'معلم الاختبار',
      scheduleDays: [0],
    },
  });
  expect(circle.ok(), await circle.text()).toBe(true);
  const { circle: created } = (await circle.json()) as { circle: { id: string } };
  const student = await request.post(`${API}/circles/${created.id}/students`, {
    headers,
    data: {
      fullName: studentName,
      gender: 'MALE',
      guardians: [{ phone: guardianPhone, name: 'ولي الاختبار' }],
    },
  });
  expect(student.ok(), await student.text()).toBe(true);
}

test('the dashboard, from sign-in to a new admin', async ({ page, request }) => {
  expect(ownerPhone, 'run through tool/run_e2e.sh').not.toBe('');

  // Sign in as the owner admin.
  await page.goto('/sign-in');
  await page.getByLabel('رقم الهاتف').fill(ownerPhone);
  await page.getByLabel('كلمة المرور').fill(ownerPassword);
  await page.getByRole('button', { name: 'دخول' }).click();
  await expect(page.getByRole('heading', { name: 'المساجد', level: 1 })).toBeVisible();

  // Add a mosque; its code is shown at once.
  await page.getByRole('button', { name: '+ إضافة مسجد' }).click();
  const add = page.getByRole('dialog', { name: 'إضافة مسجد' });
  await add.getByLabel('اسم المسجد').fill(mosqueName);
  await add.getByLabel('اسم المدير').fill('مدير الاختبار');
  await add.getByLabel('رقم هاتف المدير').fill(local(managerPhone));
  await add.getByRole('button', { name: 'إضافة المسجد' }).click();
  await expect(page.getByRole('dialog', { name: `أُضيف ${mosqueName}` })).toBeVisible();
  await page.waitForTimeout(300);
  await expect(page.getByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toHaveCount(0);
  await expect(page.getByRole('link', { name: 'إرسال عبر واتساب' })).toHaveAttribute(
    'href',
    /^https:\/\/wa\.me\//,
  );
  const managerCode = await codeIn(page);
  // Browser Back asks first and keeps the code on screen.
  await page.goBack();
  await expect(page.getByText('أغلقت الرمز؟ لن يظهر مرة أخرى')).toBeVisible();
  await page.getByRole('dialog').getByRole('button', { name: 'رجوع' }).click();
  expect(await codeIn(page)).toBe(managerCode);
  await expect(page).toHaveURL(/\/mosques$/);
  await closeCodeSheet(page);
  await expect(
    page.getByRole('link', { name: new RegExp(`بانتظار المدير`) }).first(),
  ).toBeVisible();
  await noSidewaysScroll(page, 'mosques');

  // Closing the sheet removed its history entry: Back from the mosque page returns here.
  await page.getByRole('link', { name: new RegExp(run) }).click();
  await page.goBack();
  await expect(page).toHaveURL(/\/mosques$/);

  // Its page; the manager joins and adds a student.
  await page.getByRole('link', { name: new RegExp(run) }).click();
  await expect(page.getByRole('heading', { name: mosqueName })).toBeVisible();
  const mosqueId = page.url().split('/').pop() ?? '';
  await seedStudent(request, mosqueId, managerCode);

  // Deactivate, then a transfer code for the student.
  await page.getByRole('button', { name: 'إيقاف المسجد' }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'إيقاف المسجد' }).click();
  await expect(page.getByText('موقوف')).toBeVisible();
  await page.getByRole('button', { name: `رمز نقل: ${studentName}` }).click();
  await expect(page.getByRole('dialog', { name: 'رمز النقل' })).toBeVisible();
  expect(await codeIn(page)).toMatch(/^[0-9A-Z]{6,}$/);
  await closeCodeSheet(page);
  await noSidewaysScroll(page, 'mosque');

  // The guardian forgot their password: look them up and send a new code.
  await page.getByRole('button', { name: 'رجوع' }).click();
  await page.getByRole('button', { name: 'الحسابات' }).click();
  await page.getByLabel('رقم الهاتف').fill(local(guardianPhone));
  await page.getByRole('button', { name: 'بحث' }).click();
  await expect(page.getByText(`ولي أمر ${studentName}`)).toBeVisible();
  await page.getByRole('button', { name: 'إرسال رمز جديد' }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'إرسال رمز جديد' }).click();
  await expect(page.getByRole('link', { name: 'إرسال عبر واتساب' })).toBeVisible();
  await closeCodeSheet(page);
  await noSidewaysScroll(page, 'accounts');

  // Add an admin; the owner (signed in) has no remove button.
  await page.getByRole('button', { name: 'المشرفون' }).click();
  await page.getByRole('button', { name: '+ إضافة مشرف' }).click();
  const addAdmin = page.getByRole('dialog', { name: 'إضافة مشرف' });
  await addAdmin.getByLabel('الاسم').fill(newAdminName);
  await addAdmin.getByLabel('رقم الهاتف').fill(local(adminPhone));
  await addAdmin.getByRole('button', { name: 'إضافة المشرف' }).click();
  await expect(page.getByRole('dialog', { name: `أُضيف ${newAdminName}` })).toBeVisible();
  const adminCode = await codeIn(page);
  await closeCodeSheet(page);
  await noSidewaysScroll(page, 'admins');

  // Sign out, and the new admin signs in for the first time with the code.
  await page.getByRole('button', { name: 'خروج' }).click();
  await page.getByRole('link', { name: 'لدي رمز دعوة' }).click();
  await expect(page.getByRole('heading', { name: 'الدخول أول مرة' })).toBeVisible();
  await page.getByLabel('رقم الهاتف').fill(local(adminPhone));
  await page.getByLabel('رمز الدعوة').fill(adminCode);
  await page.getByLabel('كلمة مرور جديدة').fill(`admin-${run}-pass`);
  await page.getByRole('button', { name: 'متابعة' }).click();
  await expect(page.getByRole('heading', { name: 'المساجد', level: 1 })).toBeVisible();

  // Nobody can remove the owner admin, nor themselves.
  await page.getByRole('button', { name: 'المشرفون' }).click();
  const owner = page.getByRole('article').filter({ hasText: 'المشرف المالك' }).first();
  await expect(owner).toBeVisible();
  await expect(owner.getByRole('button')).toHaveCount(0);
  const self = page.getByRole('article', { name: newAdminName });
  await expect(self.getByText('أنت')).toBeVisible();
  await expect(self.getByRole('button')).toHaveCount(0);
});
