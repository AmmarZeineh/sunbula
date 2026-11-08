import { FixedClock } from '../../../../test/support/fixed-clock';
import { sharedMushafIndex } from '../../../../test/support/mushaf';
import { MAX_MISTAKES, type Mistake } from './mistake';
import { NOTE_MAX_LENGTH, Recitation, type RecitationContentInput } from './recitation';

const mushaf = sharedMushafIndex();
const clock = new FixedClock(new Date('2026-11-04T10:00:00Z'));

const NABA = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };

function content(overrides: Partial<RecitationContentInput> = {}): RecitationContentInput {
  return { range: NABA, grade: 'VERY_GOOD', mistakes: [], ...overrides };
}

function create(overrides: Partial<RecitationContentInput> = {}): Recitation {
  return Recitation.create(
    {
      idempotencyKey: 'key',
      studentId: 'st',
      circleId: 'c',
      mosqueId: 'm',
      sessionId: null,
      recordedBy: 't',
      ...content(overrides),
    },
    mushaf,
    clock,
  );
}

const mistake = (surah: number, ayah: number, word: number, type: Mistake['type'] = 'FORGOT') => ({
  surah,
  ayah,
  word,
  type,
});

describe('Recitation', () => {
  it('rejects 78:10 → 78:1 with INVALID_RANGE', () => {
    expect(() =>
      create({ range: { from: { surah: 78, ayah: 10 }, to: { surah: 78, ayah: 1 } } }),
    ).toThrow(expect.objectContaining({ code: 'INVALID_RANGE', kind: 'validation' }));
  });

  it('rejects 2:287 with INVALID_AYAH', () => {
    expect(() =>
      create({ range: { from: { surah: 2, ayah: 280 }, to: { surah: 2, ayah: 287 } } }),
    ).toThrow(expect.objectContaining({ code: 'INVALID_AYAH', kind: 'validation' }));
    expect(() =>
      create({ range: { from: { surah: 1, ayah: 0 }, to: { surah: 1, ayah: 7 } } }),
    ).toThrow(expect.objectContaining({ code: 'INVALID_AYAH' }));
  });

  it('rejects a mistake on 79:1:1 when range is 78:1–78:40 with MISTAKE_OUTSIDE_RANGE', () => {
    expect(() => create({ mistakes: [mistake(79, 1, 1)] })).toThrow(
      expect.objectContaining({ code: 'MISTAKE_OUTSIDE_RANGE', kind: 'validation' }),
    );
    expect(() => create({ mistakes: [mistake(77, 50, 1)] })).toThrow(
      expect.objectContaining({ code: 'MISTAKE_OUTSIDE_RANGE' }),
    );
  });

  it('accepts mistakes on the first word of `from` and the last word of `to`', () => {
    const lastWordOf7840 = mushaf.wordCountOfAyah(mushaf.globalIndex({ surah: 78, ayah: 40 }));
    const recitation = create({
      mistakes: [mistake(78, 1, 1), mistake(78, 40, lastWordOf7840, 'PROMPTED')],
    });
    expect(recitation.toProps().mistakes).toEqual([
      mistake(78, 1, 1),
      mistake(78, 40, lastWordOf7840, 'PROMPTED'),
    ]);
  });

  it('rejects a mistake on 113:4:1 for a range 112:1–113:3 crossing surahs', () => {
    const range = { from: { surah: 112, ayah: 1 }, to: { surah: 113, ayah: 3 } };
    expect(() => create({ range, mistakes: [mistake(113, 3, 1)] })).not.toThrow();
    expect(() => create({ range, mistakes: [mistake(113, 4, 1)] })).toThrow(
      expect.objectContaining({ code: 'MISTAKE_OUTSIDE_RANGE' }),
    );
  });

  it('rejects a mistake on a word the ayah does not have with INVALID_WORD', () => {
    // 78:1 has two words.
    for (const word of [0, 3]) {
      expect(() => create({ mistakes: [mistake(78, 1, word)] })).toThrow(
        expect.objectContaining({ code: 'INVALID_WORD', kind: 'validation' }),
      );
    }
    expect(() => create({ mistakes: [mistake(78, 41, 1)] })).toThrow(
      expect.objectContaining({ code: 'INVALID_AYAH' }),
    );
  });

  it('rejects two mistakes on the same word with DUPLICATE_MISTAKE', () => {
    expect(() =>
      create({ mistakes: [mistake(78, 2, 1, 'FORGOT'), mistake(78, 2, 1, 'TAJWEED')] }),
    ).toThrow(expect.objectContaining({ code: 'DUPLICATE_MISTAKE', kind: 'validation' }));
  });

  it('accepts a range crossing surahs 113:1 → 114:6', () => {
    const recitation = create({
      range: { from: { surah: 113, ayah: 1 }, to: { surah: 114, ayah: 6 } },
      mistakes: [mistake(113, 5, 1), mistake(114, 1, 2, 'PROMPTED')],
    });
    expect(recitation.toProps()).toMatchObject({
      range: { from: { surah: 113, ayah: 1 }, to: { surah: 114, ayah: 6 } },
      fromGlobal: 6226,
      toGlobal: 6236,
    });
  });

  it('is recorded with who and when; mistakes are kept in mushaf order', () => {
    const recitation = create({
      note: '  well done  ',
      mistakes: [mistake(78, 40, 1, 'TAJWEED'), mistake(78, 2, 2), mistake(78, 2, 1)],
    });
    expect(recitation.toProps()).toEqual({
      id: expect.any(String),
      idempotencyKey: 'key',
      studentId: 'st',
      circleId: 'c',
      mosqueId: 'm',
      sessionId: null,
      recordedBy: 't',
      recordedAt: clock.now(),
      updatedAt: clock.now(),
      submissionHash: expect.stringMatching(/^[0-9a-f]{64}$/),
      range: NABA,
      fromGlobal: mushaf.globalIndex({ surah: 78, ayah: 1 }),
      toGlobal: mushaf.globalIndex({ surah: 78, ayah: 40 }),
      grade: 'VERY_GOOD',
      note: 'well done',
      mistakes: [mistake(78, 2, 1), mistake(78, 2, 2), mistake(78, 40, 1, 'TAJWEED')],
    });
  });

  it('keeps no blank note and refuses one over 1000 characters with NOTE_TOO_LONG', () => {
    expect(create({ note: '   ' }).toProps().note).toBeNull();
    expect(create().toProps().note).toBeNull();
    expect(create({ note: 'x'.repeat(NOTE_MAX_LENGTH) }).toProps().note).toHaveLength(1000);
    expect(() => create({ note: 'x'.repeat(NOTE_MAX_LENGTH + 1) })).toThrow(
      expect.objectContaining({ code: 'NOTE_TOO_LONG', kind: 'validation' }),
    );
  });

  it('refuses more than 500 mistakes with TOO_MANY_MISTAKES', () => {
    // Al-Baqarah has more than 500 words in its first 40 ayahs.
    const range = { from: { surah: 2, ayah: 1 }, to: { surah: 2, ayah: 286 } };
    const words: ReturnType<typeof mistake>[] = [];
    for (let ayah = 1; words.length <= MAX_MISTAKES; ayah++) {
      const count = mushaf.wordCountOfAyah(mushaf.globalIndex({ surah: 2, ayah }));
      for (let word = 1; word <= count; word++) words.push(mistake(2, ayah, word));
    }
    expect(() => create({ range, mistakes: words.slice(0, MAX_MISTAKES) })).not.toThrow();
    expect(() => create({ range, mistakes: words.slice(0, MAX_MISTAKES + 1) })).toThrow(
      expect.objectContaining({ code: 'TOO_MANY_MISTAKES', kind: 'validation' }),
    );
  });

  it('counts toward memorization unless graded REPEAT', () => {
    expect(create({ grade: 'EXCELLENT' }).isPassing).toBe(true);
    expect(create({ grade: 'GOOD' }).isPassing).toBe(true);
    expect(create({ grade: 'REPEAT' }).isPassing).toBe(false);
  });

  it('matches the same submission regardless of mistake order or note padding', () => {
    const recitation = create({ note: 'ok', mistakes: [mistake(78, 2, 1), mistake(78, 3, 1)] });
    const same = content({ note: ' ok ', mistakes: [mistake(78, 3, 1), mistake(78, 2, 1)] });
    expect(recitation.isSameSubmission('st', same, null, mushaf)).toBe(true);
    expect(recitation.isSameSubmission('other', same, null, mushaf)).toBe(false);
    expect(recitation.isSameSubmission('st', same, 'session', mushaf)).toBe(false);
    for (const changed of [
      content({ note: 'ok', grade: 'GOOD', mistakes: same.mistakes }),
      content({ note: 'ok!', mistakes: same.mistakes }),
      content({ note: 'ok', mistakes: [mistake(78, 2, 1)] }),
      content({ note: 'ok', mistakes: [mistake(78, 2, 1, 'TAJWEED'), mistake(78, 3, 1)] }),
      content({
        note: 'ok',
        mistakes: same.mistakes,
        range: { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 39 } },
      }),
    ]) {
      expect(recitation.isSameSubmission('st', changed, null, mushaf)).toBe(false);
    }
  });

  describe('correct', () => {
    it('replaces the content, keeps who and when, and reports before and after', () => {
      const recitation = create({ note: 'first', mistakes: [mistake(78, 2, 1)] });
      const later = new FixedClock(new Date('2026-11-04T12:00:00Z'));
      const change = recitation.correct(
        content({
          range: { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 30 } },
          grade: 'REPEAT',
          mistakes: [mistake(78, 30, 1, 'HESITATION')],
        }),
        mushaf,
        later,
      );
      expect(change).toEqual({
        before: {
          from: { surah: 78, ayah: 1 },
          to: { surah: 78, ayah: 40 },
          grade: 'VERY_GOOD',
          note: 'first',
          mistakes: [{ surah: 78, ayah: 2, word: 1, type: 'FORGOT' }],
        },
        after: {
          from: { surah: 78, ayah: 1 },
          to: { surah: 78, ayah: 30 },
          grade: 'REPEAT',
          note: null,
          mistakes: [{ surah: 78, ayah: 30, word: 1, type: 'HESITATION' }],
        },
      });
      expect(recitation.toProps()).toMatchObject({
        recordedBy: 't',
        recordedAt: clock.now(),
        updatedAt: later.now(),
        toGlobal: mushaf.globalIndex({ surah: 78, ayah: 30 }),
        grade: 'REPEAT',
        note: null,
      });
    });

    it('keeps matching the original submission, not the corrected content', () => {
      const original = content({ note: 'first', mistakes: [mistake(78, 2, 1)] });
      const recitation = create(original);
      const hash = recitation.toProps().submissionHash;
      expect(hash).toMatch(/^[0-9a-f]{64}$/);
      const corrected = content({ grade: 'REPEAT', mistakes: [] });
      recitation.correct(corrected, mushaf, clock);
      expect(recitation.toProps().submissionHash).toBe(hash);
      expect(recitation.isSameSubmission('st', original, null, mushaf)).toBe(true);
      expect(recitation.isSameSubmission('st', corrected, null, mushaf)).toBe(false);
    });

    it('changes nothing and returns null for the same content', () => {
      const recitation = create({ note: 'n', mistakes: [mistake(78, 2, 1), mistake(78, 3, 1)] });
      const before = recitation.toProps();
      const later = new FixedClock(new Date('2026-11-04T12:00:00Z'));
      expect(
        recitation.correct(
          content({ note: 'n', mistakes: [mistake(78, 3, 1), mistake(78, 2, 1)] }),
          mushaf,
          later,
        ),
      ).toBeNull();
      expect(recitation.toProps()).toEqual(before);
    });

    it('validates the replacement like a new recitation', () => {
      const recitation = create();
      expect(() =>
        recitation.correct(content({ mistakes: [mistake(79, 1, 1)] }), mushaf, clock),
      ).toThrow(expect.objectContaining({ code: 'MISTAKE_OUTSIDE_RANGE' }));
      expect(recitation.toProps().mistakes).toEqual([]);
    });
  });
});
