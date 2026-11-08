import { absenceRecordedText, recitationRecordedText } from './notification-text';

describe('notification text', () => {
  it('recitation: the exact Arabic title and body', () => {
    expect(
      recitationRecordedText({
        studentName: 'عمر',
        from: { surahName: 'النبإ', ayah: 1 },
        to: { surahName: 'النبإ', ayah: 40 },
        grade: 'VERY_GOOD',
      }),
    ).toEqual({
      title: 'تسميع جديد لـ عمر',
      body: 'النبإ 1 إلى النبإ 40، التقييم: جيد جداً',
    });
  });

  it('recitation across surahs names both surahs', () => {
    expect(
      recitationRecordedText({
        studentName: 'عمر',
        from: { surahName: 'الفاتحة', ayah: 7 },
        to: { surahName: 'البقرة', ayah: 5 },
        grade: 'EXCELLENT',
      }).body,
    ).toBe('الفاتحة 7 إلى البقرة 5، التقييم: ممتاز');
  });

  it.each([
    ['EXCELLENT', 'ممتاز'],
    ['VERY_GOOD', 'جيد جداً'],
    ['GOOD', 'جيد'],
    ['REPEAT', 'يُعاد'],
  ] as const)('recitation graded %s ends with %s', (grade, label) => {
    const text = recitationRecordedText({
      studentName: 'عمر',
      from: { surahName: 'الناس', ayah: 1 },
      to: { surahName: 'الناس', ayah: 6 },
      grade,
    });
    expect(text.body).toBe(`الناس 1 إلى الناس 6، التقييم: ${label}`);
  });

  it('absence: the exact Arabic title and body', () => {
    expect(
      absenceRecordedText({ studentName: 'عمر', circleName: 'الفجر', date: '2026-11-04' }),
    ).toEqual({
      title: 'غياب عمر',
      body: 'سُجّل غياب عمر عن حلقة الفجر بتاريخ 2026-11-04',
    });
  });
});
