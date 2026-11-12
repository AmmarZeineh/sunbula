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

  nav: {
    mosques: 'المساجد',
    accounts: 'الحسابات',
    admins: 'المشرفون',
    // Provisional: not in a mockup.
    back: 'رجوع',
  },

  feedback: {
    retry: 'إعادة المحاولة',
    loading: 'جارٍ التحميل',
  },

  invite: {
    sendTo: (name: string, phone: string) => `أرسل رمز الدعوة إلى ${name} (${phone})`,
    // Provisional: not in a mockup.
    sendToPhone: (phone: string) => `أرسل رمز الدعوة إلى ${phone}`,
    until: (date: string) => `حتى ${date}`,
    whatsapp: 'إرسال عبر واتساب',
    copy: 'نسخ الرسالة',
    copied: 'نُسخت الرسالة',
    // Provisional: not in a mockup.
    copyFailed: 'تعذّر النسخ. أرسل الرمز عبر واتساب.',
    once: 'لن يظهر الرمز مرة أخرى.',
  },

  mosques: {
    title: 'المساجد',
    hint: (count: string, active: string) => `${count}، ${active} مفعّلة`,
    all: 'كل المساجد',
    add: '+ إضافة مسجد',
    search: 'ابحث باسم المسجد أو رقم المدير',
    // Provisional: not in a mockup.
    empty: 'لا توجد مساجد بعد. أضف أول مسجد.',
    // Provisional: not in a mockup.
    noResults: 'لا نتائج لهذا البحث.',
    manager: (who: string) => `المدير: ${who}`,
    notJoined: 'لم يدخل بعد',
    active: 'مفعّل',
    waiting: 'بانتظار المدير',
    deactivated: 'موقوف',
    addTitle: 'إضافة مسجد',
    addSub: 'سيصل المدير رمز دعوة ليدخل إلى التطبيق',
    name: 'اسم المسجد',
    managerName: 'اسم المدير',
    managerPhone: 'رقم هاتف المدير',
    addButton: 'إضافة المسجد',
    added: (name: string) => `أُضيف ${name}`,
    // Provisional: not in a mockup.
    addedNoCode: (name: string) => `أُضيف ${name}. للمدير حساب من قبل، فيدخل بكلمة مروره.`,
    reissueHint: 'يمكنك إصدار رمز جديد من صفحة المسجد.',
    addedOn: (date: string) => `أُضيف في ${date}`,
    since: (date: string) => `منذ ${date}`,
    rename: 'تعديل اسم المسجد',
    // Provisional: not in a mockup.
    save: 'حفظ',
    newCode: 'إرسال رمز جديد للمدير',
    // Provisional: not in a mockup.
    newCodeTitle: 'إرسال رمز جديد للمدير؟',
    // Provisional: not in a mockup.
    newCodeBody: 'يتوقف أي رمز سابق لم يُستخدم.',
    // Provisional: not in a mockup.
    newCodeConfirm: 'إرسال رمز جديد',
    // Provisional: not in a mockup.
    newCodeShown: (mosque: string) => `رمز جديد لمدير ${mosque}`,
    // Provisional: not in a mockup.
    openAccounts: 'فتح الحسابات',
    changeManager: 'تغيير المدير',
    // Provisional: not in a mockup.
    changeManagerBody: 'يفقد المدير الحالي إدارة المسجد، وتبقى سجلات المسجد كما هي.',
    // Provisional: not in a mockup.
    newManagerName: 'اسم المدير الجديد',
    // Provisional: not in a mockup.
    newManagerPhone: 'رقم هاتف المدير الجديد',
    // Provisional: not in a mockup.
    managerChanged: (mosque: string) => `تغيّر مدير ${mosque}`,
    // Provisional: not in a mockup.
    managerChangedNoCode: 'تغيّر المدير. له حساب من قبل، فيدخل بكلمة مروره.',
    deactivate: 'إيقاف المسجد',
    // Provisional: not in a mockup.
    deactivateTitle: (mosque: string) => `إيقاف ${mosque}؟`,
    deactivateNote: 'إيقاف المسجد لا يحذف أي سجل، ويمكن إعادة تفعيله.',
    // Provisional: not in a mockup.
    reactivate: 'إعادة تفعيل المسجد',
    // Provisional: not in a mockup.
    reactivateTitle: (mosque: string) => `إعادة تفعيل ${mosque}؟`,
    // Provisional: not in a mockup.
    reactivateBody: 'يعود المدير والمعلمون إلى العمل فيه كما كانوا.',
    // Provisional: not in a mockup.
    reactivateConfirm: 'إعادة التفعيل',
  },

  transfer: {
    students: 'طلاب المسجد',
    issue: 'رمز نقل',
    issueFor: (name: string) => `رمز نقل: ${name}`,
    // Provisional: not in a mockup.
    inactive: 'غير نشط',
    // Provisional: not in a mockup.
    none: 'لا طلاب في هذا المسجد.',
    note: 'يُعطى الرمز لولي الأمر ليقدّمه لمدير المسجد الجديد. صالح ٧ أيام، مرة واحدة.',
    title: 'رمز النقل',
    for: (name: string) => `انقل ${name} إلى مسجد آخر`,
    hint: 'أعطِ هذا الرمز لمدير المسجد الآخر ليستقبل الطالب.',
    validUntil: (date: string) => `صالح حتى ${date}`,
    once: 'لن يظهر هذا الرمز مرة أخرى. إن ضاع، أنشئ رمزًا جديدًا، فيبطل القديم.',
    copy: 'نسخ الرمز',
    copied: 'نُسخ الرمز',
  },

  accounts: {
    title: 'نسي كلمة المرور؟',
    hint: 'ابحث برقم الهاتف وأرسل رمزًا جديدًا',
    phone: 'رقم الهاتف',
    // Provisional: not in a mockup.
    search: 'بحث',
    newCode: 'إرسال رمز جديد',
    newCodeNote: 'عند استخدام الرمز الجديد يختار كلمة مرور جديدة.',
    // Provisional: not in a mockup.
    confirmTitle: (who: string) => `إرسال رمز جديد إلى ${who}؟`,
    // Provisional: not in a mockup.
    confirmBody: 'تتوقف الرموز السابقة. عند استخدام الرمز الجديد يختار كلمة مرور جديدة.',
    // Provisional: not in a mockup.
    codeTitle: (who: string) => `رمز جديد لـ${who}`,
    // Provisional: not in a mockup.
    reissueHint: 'يمكنك إصدار رمز جديد من تبويب الحسابات.',
    // Provisional: not in a mockup.
    notJoined: 'لم يدخل بعد',
    // Provisional: not in a mockup.
    noRoles: 'لا أدوار حالية في المساجد.',
    teacher: (mosque: string) => `معلّم في ${mosque}`,
    // Provisional: not in a mockup.
    manager: (mosque: string) => `مدير ${mosque}`,
    // Provisional: not in a mockup (the mockup reads "ولي أمر في مسجد الإيمان").
    guardian: (student: string, mosque: string | null) =>
      mosque ? `ولي أمر ${student} في ${mosque}` : `ولي أمر ${student}`,
    // Provisional: not in a mockup.
    admin: 'مشرف على المنصة',
    // Provisional: not in a mockup.
    adminNote: 'هذا حساب مشرف. يُرسل له الرمز من تبويب المشرفين.',
    // Provisional: not in a mockup.
    openAdmins: 'فتح المشرفين',
  },

  admins: {
    title: 'المشرفون',
    // Provisional: not in a mockup.
    hint: 'من يدير المنصة',
    // Provisional: not in a mockup.
    all: 'كل المشرفين',
    // Provisional: not in a mockup.
    add: '+ إضافة مشرف',
    // Provisional: not in a mockup.
    owner: 'المشرف المالك',
    // Provisional: not in a mockup.
    you: 'أنت',
    // Provisional: not in a mockup.
    waiting: 'بانتظار أول دخول',
    // Provisional: not in a mockup.
    newCode: 'رمز جديد',
    // Provisional: not in a mockup.
    remove: 'إزالة',
    // Provisional: not in a mockup.
    addTitle: 'إضافة مشرف',
    // Provisional: not in a mockup.
    addSub: 'للمشرف كل صلاحيات لوحة الإدارة. يصله رمز دعوة ليدخل إليها.',
    // Provisional: not in a mockup.
    name: 'الاسم',
    phone: 'رقم الهاتف',
    // Provisional: not in a mockup.
    addButton: 'إضافة المشرف',
    added: (name: string) => `أُضيف ${name}`,
    // Provisional: not in a mockup.
    addedNoCode: (name: string) => `أُضيف ${name}. له حساب من قبل، فيدخل بكلمة مروره.`,
    // Provisional: not in a mockup.
    reissueHint: 'يمكنك إصدار رمز جديد من تبويب المشرفين.',
    // Provisional: not in a mockup.
    removeTitle: (who: string) => `إزالة ${who} من المشرفين؟`,
    // Provisional: not in a mockup.
    removeBody: 'يخرج من لوحة الإدارة فورًا، وتبقى أدواره الأخرى في المساجد كما هي.',
    // Provisional: not in a mockup.
    removed: (who: string) => `أُزيل ${who} من المشرفين.`,
    // Provisional: not in a mockup.
    empty: 'لا مشرفين.',
  },

  auth: {
    // Provisional: not in a mockup.
    signInTitle: 'تسجيل الدخول',
    // Provisional: not in a mockup.
    signInHint: 'لوحة إدارة المنصة',
    phone: 'رقم الهاتف',
    password: 'كلمة المرور',
    // Provisional: not in a mockup.
    passwordMissing: 'اكتب كلمة المرور.',
    signIn: 'دخول',
    // Provisional: not in a mockup.
    haveCode: 'لدي رمز دعوة',
    // Provisional: not in a mockup.
    redeemTitle: 'الدخول أول مرة',
    // Provisional: not in a mockup.
    redeemHint: 'أدخل رمز الدعوة واختر كلمة مرور',
    code: 'رمز الدعوة',
    newPassword: 'كلمة مرور جديدة',
    continue: 'متابعة',
    // Provisional: not in a mockup.
    backToSignIn: 'لدي كلمة مرور',
    // Provisional: not in a mockup.
    notAdmin: 'هذا الحساب ليس حساب مشرف على المنصة.',
    // Provisional: not in a mockup.
    idleNotice: 'خرجت تلقائيًا بعد ٣٠ دقيقة دون نشاط.',
    // Provisional: not in a mockup.
    checking: 'جارٍ التحقق من الجلسة',
    // Provisional: not in a mockup.
    signOut: 'خروج',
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
    TOO_MANY_REQUESTS: 'محاولات كثيرة. انتظر دقيقة ثم حاول.',
    INTERNAL_ERROR: 'حدث خطأ في الخادم. حاول لاحقًا.',
    SESSION_EXPIRED: 'انتهت الجلسة. سجّل الدخول من جديد.',
    // Provisional: not in a mockup.
    OFFLINE: 'لا يوجد اتصال بالإنترنت. تحقّق منه ثم حاول مرة أخرى.',
    generic: 'تعذّر إتمام الطلب. حاول مرة أخرى.',
  } satisfies Record<string, string>,
} as const;
