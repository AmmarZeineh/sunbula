import { normalize } from '../src/normalize';

describe('normalize', () => {
  it('strips harakat, shadda, sukun and tanween', () => {
    expect(normalize('بِسْمِ')).toBe('بسم');
    expect(normalize('رَبِّ')).toBe('رب');
    expect(normalize('نُورٌ')).toBe('نور');
    expect(normalize('دَرْسًا')).toBe('درسا');
  });

  it('strips the superscript alef and Quranic annotation marks', () => {
    expect(normalize('ٱلرَّحْمَٰنِ')).toBe('الرحمن');
    expect(normalize('ٱلْكِتَٰبُۖ')).toBe('الكتب'); // pause mark U+06D6
    expect(normalize('ٱلۡحَمۡدُ')).toBe('الحمد'); // QPC sukun U+06E1
    expect(normalize('بِهِۦ')).toBe('به'); // small waw U+06E6
    expect(normalize('ؚۭؐۖ')).toBe('');
  });

  it('strips QPC open tanween (Arabic Extended-A marks)', () => {
    expect(normalize('كِتَٰبࣱ')).toBe('كتب');
    expect(normalize('رَحِيمٗا')).toBe('رحيما');
  });

  it('strips tatweel', () => {
    expect(normalize('ٱلْـَٔاخِرَةِ')).toBe('الاخرة');
  });

  it('unifies alef variants', () => {
    expect(normalize('أَإِآٱ')).toBe('اااا');
  });

  it('maps alef maqsura to ya', () => {
    expect(normalize('فِى')).toBe('في');
    expect(normalize('عَلَىٰ')).toBe('علي');
  });

  it('keeps hamza and hamza carriers as letters', () => {
    expect(normalize('شَىْءٍ')).toBe('شيء');
    expect(normalize('يُؤْمِنُونَ')).toBe('يؤمنون');
    expect(normalize('بَارِئِكُمْ')).toBe('بارئكم');
  });

  it('makes Tanzil and QPC encodings of the same word equal', () => {
    expect(normalize('ٱلْمُسْتَقِيمَ')).toBe(normalize('ٱلۡمُسۡتَقِيمَ'));
    expect(normalize('ٱلَّذِى')).toBe(normalize('ٱلَّذِي'));
  });

  it('keeps distinct letters distinct', () => {
    expect(normalize('قَالَ')).not.toBe(normalize('قَلَ'));
    expect(normalize('ة')).not.toBe(normalize('ه'));
  });
});
