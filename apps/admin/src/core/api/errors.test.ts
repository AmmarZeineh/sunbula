import { ApiError, errorMessage } from './errors';

describe('errorMessage', () => {
  it.each([
    ['NOT_ALLOWED', 'لا تملك صلاحية هذا الإجراء.'],
    ['MOSQUE_ACTIVE', 'المسجد مفعّل، ومديره هو من يصدر رمز النقل.'],
    [
      'ACCOUNT_ALREADY_ACTIVE',
      'لهذا الحساب كلمة مرور من قبل. أرسل له رمزًا جديدًا من تبويب الحسابات.',
    ],
    ['OWNER_ADMIN', 'المشرف المالك يُدار من الخادم فقط.'],
    ['CANNOT_REVOKE_SELF', 'لا يمكنك إزالة نفسك.'],
    ['ALREADY_ADMIN', 'هذا الرقم لمشرف من قبل.'],
    ['INVALID_PHONE', 'رقم الهاتف غير صحيح.'],
    ['ACCOUNT_NOT_FOUND', 'لا يوجد حساب بهذا الرقم.'],
    ['OFFLINE', 'لا يوجد اتصال بالإنترنت. تحقّق منه ثم حاول مرة أخرى.'],
  ])('%s has its message', (code, message) => {
    expect(errorMessage(new ApiError(code, 400))).toBe(message);
  });

  it('an unknown code or a thrown bug gets the generic message', () => {
    expect(errorMessage(new ApiError('SOMETHING_NEW', 400))).toBe(
      'تعذّر إتمام الطلب. حاول مرة أخرى.',
    );
    expect(errorMessage(new Error('bug'))).toBe('تعذّر إتمام الطلب. حاول مرة أخرى.');
  });
});
