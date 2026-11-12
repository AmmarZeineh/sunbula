/**
 * Every string the dashboard shows. Copy from the approved mockups (brainstorming,
 * 2026-11-12) is approved. Copy reused from the phone app (`apps/mobile/lib/l10n/app_ar.arb`) is
 * approved there. Anything else is marked `// Provisional: not in a mockup.` until the owner
 * approves it.
 */
export const ar = {
  brand: 'سنبلة · إدارة المنصة',

  sheet: {
    // Provisional: not in a mockup.
    guardTitle: 'أغلقت الرمز؟ لن يظهر مرة أخرى',
    // Provisional: not in a mockup.
    guardBack: 'رجوع',
    // Provisional: not in a mockup.
    guardClose: 'إغلاق',
    // Provisional: not in a mockup.
    close: 'إغلاق',
  },

  errors: {
    NOT_ALLOWED: 'لا تملك صلاحية هذا الإجراء.',
    MOSQUE_ACTIVE: 'المسجد مفعّل، ومديره هو من يصدر رمز النقل.',
    // Provisional: not in a mockup (the app's text points to the platform admin).
    ACCOUNT_ALREADY_ACTIVE: 'لهذا الحساب كلمة مرور من قبل. أرسل له رمزًا جديدًا من تبويب الحسابات.',
    // Provisional: not in a mockup.
    OWNER_ADMIN: 'المشرف المالك يُدار من الخادم فقط.',
    // Provisional: not in a mockup.
    CANNOT_REVOKE_SELF: 'لا يمكنك إزالة نفسك.',
    // Provisional: not in a mockup.
    ALREADY_ADMIN: 'هذا الرقم لمشرف من قبل.',
    INVALID_PHONE: 'رقم الهاتف غير صحيح.',
    // Provisional: not in a mockup.
    ACCOUNT_NOT_FOUND: 'لا يوجد حساب بهذا الرقم.',
    MOSQUE_NOT_FOUND: 'المسجد غير موجود.',
    INVALID_MOSQUE_NAME: 'اسم المسجد من حرف إلى ١٢٠ حرفًا.',
    INVALID_NAME: 'الاسم من حرف إلى ١٢٠ حرفًا.',
    INVALID_CREDENTIALS: 'رقم الهاتف أو كلمة المرور غير صحيح.',
    INVALID_INVITE: 'الرمز غير صحيح. تأكد منه أو اطلب رمزًا جديدًا',
    INVITE_CODE_MISMATCH: 'رمز الدعوة غير صحيح.',
    INVITE_EXPIRED: 'انتهت صلاحية الدعوة. اطلب دعوة جديدة.',
    INVITE_LOCKED: 'محاولات خاطئة كثيرة. اطلب دعوة جديدة.',
    INVITE_REVOKED: 'أُلغيت هذه الدعوة. اطلب دعوة جديدة.',
    INVITE_USED: 'استُخدمت هذه الدعوة من قبل. سجّل الدخول بكلمة المرور.',
    PASSWORD_TOO_SHORT: 'كلمة المرور ٨ أحرف على الأقل.',
    RATE_LIMITED: 'محاولات كثيرة. انتظر دقيقة ثم حاول.',
    INTERNAL_ERROR: 'حدث خطأ في الخادم. حاول لاحقًا.',
    SESSION_EXPIRED: 'انتهت الجلسة. سجّل الدخول من جديد.',
    // Provisional: not in a mockup.
    OFFLINE: 'لا يوجد اتصال بالإنترنت. تحقّق منه ثم حاول مرة أخرى.',
    generic: 'تعذّر إتمام الطلب. حاول مرة أخرى.',
  } satisfies Record<string, string>,
} as const;
