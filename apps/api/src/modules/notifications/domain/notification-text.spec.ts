import { absenceRecordedText, recitationRecordedText } from './notification-text';

const TODAY = '2026-11-10';

const recitation = {
  studentName: 'عمر',
  date: TODAY,
  today: TODAY,
  from: { surah: 1, surahName: 'الفاتحة', ayah: 7 },
  to: { surah: 2, surahName: 'البقرة', ayah: 15 },
  grade: 'VERY_GOOD' as const,
};

const absence = { studentName: 'عمر', circleName: 'الفجر', date: TODAY, today: TODAY };

describe('notification text', () => {
  it('male recitation text', () => {
    expect(recitationRecordedText({ ...recitation, gender: 'MALE' })).toEqual({
      title: 'عمر',
      body: 'سمّع عمر اليوم الفاتحة ٧ إلى البقرة ١٥، التقدير: جيد جدًا',
    });
  });

  it('female recitation text', () => {
    expect(
      recitationRecordedText({ ...recitation, studentName: 'مريم', gender: 'FEMALE' }),
    ).toEqual({
      title: 'مريم',
      body: 'سمّعت مريم اليوم الفاتحة ٧ إلى البقرة ١٥، التقدير: جيد جدًا',
    });
  });

  it('null gender keeps neutral text', () => {
    expect(recitationRecordedText({ ...recitation, gender: null })).toEqual({
      title: 'تسميع جديد لـ عمر',
      body: 'الفاتحة ٧ إلى البقرة ١٥، التقدير: جيد جدًا',
    });
    expect(absenceRecordedText({ ...absence, gender: null })).toEqual({
      title: 'عمر',
      body: 'سُجّل غياب عمر عن الفجر',
    });
  });

  it('same-surah range collapses', () => {
    const sameSurah = {
      ...recitation,
      from: { surah: 78, surahName: 'النبإ', ayah: 1 },
      to: { surah: 78, surahName: 'النبإ', ayah: 40 },
    };
    expect(recitationRecordedText({ ...sameSurah, gender: 'MALE' }).body).toBe(
      'سمّع عمر اليوم النبإ ١ إلى ٤٠، التقدير: جيد جدًا',
    );
    expect(recitationRecordedText({ ...sameSurah, gender: null }).body).toBe(
      'النبإ ١ إلى ٤٠، التقدير: جيد جدًا',
    );
  });

  it('not-today uses the date', () => {
    expect(
      recitationRecordedText({ ...recitation, gender: 'FEMALE', date: '2026-11-09' }).body,
    ).toBe('سمّعت عمر يوم ٩ نوفمبر الفاتحة ٧ إلى البقرة ١٥، التقدير: جيد جدًا');
    expect(absenceRecordedText({ ...absence, gender: 'MALE', date: '2026-01-31' }).body).toBe(
      'غاب عمر يوم ٣١ يناير عن الفجر',
    );
  });

  it('absence text by gender', () => {
    expect(absenceRecordedText({ ...absence, gender: 'MALE' })).toEqual({
      title: 'عمر',
      body: 'غاب عمر اليوم عن الفجر',
    });
    expect(absenceRecordedText({ ...absence, studentName: 'مريم', gender: 'FEMALE' })).toEqual({
      title: 'مريم',
      body: 'غابت مريم اليوم عن الفجر',
    });
  });

  it.each([
    ['EXCELLENT', 'ممتاز'],
    ['VERY_GOOD', 'جيد جدًا'],
    ['GOOD', 'جيد'],
    ['REPEAT', 'يُعاد'],
  ] as const)('recitation graded %s ends with %s', (grade, label) => {
    const text = recitationRecordedText({ ...recitation, gender: 'MALE', grade });
    expect(text.body.endsWith(`، التقدير: ${label}`)).toBe(true);
  });

  it.each([
    ['2026-02-01', '١ فبراير'],
    ['2026-03-12', '١٢ مارس'],
    ['2026-04-05', '٥ أبريل'],
    ['2026-05-20', '٢٠ مايو'],
    ['2026-06-06', '٦ يونيو'],
    ['2026-07-07', '٧ يوليو'],
    ['2026-08-08', '٨ أغسطس'],
    ['2026-09-09', '٩ سبتمبر'],
    ['2026-10-10', '١٠ أكتوبر'],
    ['2025-12-25', '٢٥ ديسمبر'],
  ])('a past session on %s is named "%s"', (date, phrase) => {
    expect(absenceRecordedText({ ...absence, gender: 'MALE', date }).body).toBe(
      `غاب عمر يوم ${phrase} عن الفجر`,
    );
  });
});
