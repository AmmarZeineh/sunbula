import { renderHafizReview } from '../src/hafiz-review';
import { fixture, alterWord } from './fixtures/dataset';

const cp = (...points: number[]) => String.fromCodePoint(...points);

describe('renderHafizReview', () => {
  // Synthetic ayah 2:1 rewritten so Tanzil uses tatweel + hamza + fatha + alef and QUL uses أٓ.
  const ds = structuredClone(alterWord(fixture, 2, 1, 2, cp(0x0644, 0x0623, 0x0653, 0x0633)));
  ds.ayahs = ds.ayahs.map((a) =>
    a.surah === 2 && a.ayah === 1
      ? { ...a, textUthmani: `${cp(0x0633)} ${cp(0x0644, 0x0640, 0x0654, 0x064e, 0x0627, 0x0633)}` }
      : a,
  );
  const exception = { surah: 1, ayah: 2, word: 1, tanzil: [0x0643], qpc: [0x0645], reason: 'why' };
  const out = renderHafizReview(ds, [exception]);

  it('lists each exception with page, line, both texts and code points', () => {
    expect(out).toContain('### 1:2, word 1 (page 1, line 3)');
    expect(out).toContain('- QPC (shipped): م');
    expect(out).toContain('  - code points: 0643');
    expect(out).toContain('- Difference: why');
  });

  it('lists every ayah touched by the hamza-alef convention with its words', () => {
    expect(out).toContain('1 words in 1 ayahs');
    expect(out).toContain(`| 2:1 | 3 | word 2 ${cp(0x0644, 0x0623, 0x0653, 0x0633)} (line 2) |`);
  });

  it('is deterministic', () => {
    expect(renderHafizReview(ds, [exception])).toBe(out);
  });
});
