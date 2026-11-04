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

  it('folds a combining hamza on ya or waw into the hamza carrier (QPC encoding)', () => {
    // ya + kasra + hamza below ≡ ئ + kasra
    expect(
      normalize(
        String.fromCodePoint(0x0644, 0x0650, 0x0642, 0x064e, 0x0622, 0x064a, 0x0650, 0x0655),
      ),
    ).toBe(normalize(String.fromCodePoint(0x0644, 0x0650, 0x0642, 0x064e, 0x0622, 0x0626, 0x0650)));
    // waw + kasra + hamza below ≡ ؤ + kasra
    expect(normalize(String.fromCodePoint(0x0644, 0x0648, 0x0650, 0x0655))).toBe(
      normalize(String.fromCodePoint(0x0644, 0x0624, 0x0650)),
    );
  });

  it('reads a combining hamza after a consonant as ء (Tanzil encoding)', () => {
    // ra + fatha + sukun + superscript alef + hamza above ≡ ra + fatha + superscript alef + ء
    expect(normalize(String.fromCodePoint(0x0631, 0x064e, 0x0652, 0x0670, 0x0654, 0x062a))).toBe(
      normalize(String.fromCodePoint(0x0631, 0x064e, 0x0670, 0x0621, 0x06e1, 0x062a)),
    );
  });

  it('drops a hamza mark seated on tatweel', () => {
    expect(normalize(String.fromCodePoint(0x0628, 0x0650, 0x0640, 0x064e, 0x0654, 0x0627))).toBe(
      String.fromCodePoint(0x0628, 0x0627),
    );
  });
});
