jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { progressTestBed } from '../../../../test/support/progress-test-bed';
import { UNKNOWN_ID } from '../../../../test/support/students-test-bed';
import type { AyahRange } from '../../quran';
import { memorizedWordCount } from '../domain/progress-calculator';
import { GetProgressUseCase } from './get-progress.use-case';

const NABA: AyahRange = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };
const FATIHA: AyahRange = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };

async function setup() {
  const bed = await progressTestBed();
  return {
    ...bed,
    words: (ranges: AyahRange[]) => memorizedWordCount(ranges, bed.mushaf),
    progress: new GetProgressUseCase(
      bed.access,
      bed.recitationReader,
      bed.paperHistoryReader,
      bed.mushaf,
    ),
  };
}

describe('GetProgressUseCase', () => {
  it('a student without records → 0%, sources 0', async () => {
    const { progress, guardian, student, mushaf } = await setup();
    const result = await progress.execute(guardian, student.id);
    expect(result).toMatchObject({
      memorizedWords: 0,
      totalWords: mushaf.totalWords,
      percent: 0,
      sources: { app: 0, paper: 0 },
    });
    expect(result.pages).toHaveLength(604);
  });

  it('REPEAT recitation does not count', async () => {
    const { progress, guardian, student, recite, words } = await setup();
    await recite(FATIHA, 'REPEAT');
    expect((await progress.execute(guardian, student.id)).memorizedWords).toBe(0);
    await recite(NABA, 'EXCELLENT');
    const result = await progress.execute(guardian, student.id);
    expect(result.memorizedWords).toBe(words([NABA]));
    expect(result.surahs[0]).toEqual({ surah: 1, status: 'NONE' });
    expect(result.sources).toEqual({ app: words([NABA]), paper: 0 });
  });

  it('counts app and paper sources separately, overlaps once in the total', async () => {
    const { progress, teacherA, student, recite, paperJuz, words, mushaf } = await setup();
    await recite(NABA, 'VERY_GOOD');
    await recite(NABA, 'GOOD');
    await recite(FATIHA, 'GOOD');
    await paperJuz(30);
    const juz30 = mushaf.juzRange(30);
    const result = await progress.execute(teacherA, student.id);
    expect(result.sources).toEqual({ app: words([NABA, FATIHA]), paper: words([juz30]) });
    expect(result.memorizedWords).toBe(words([juz30, FATIHA]));
    expect(result.pages[0]).toBe('FULL');
    expect(result.pages[603]).toBe('FULL');
  });

  it("a former mosque's manager sees progress from that mosque's records only", async () => {
    const {
      progress,
      manager,
      otherManager,
      otherMosque,
      student,
      recite,
      paperJuz,
      transferStudent,
      words,
      mushaf,
    } = await setup();
    await recite(FATIHA);
    await paperJuz(1);
    await transferStudent();
    await paperJuz(30, otherMosque.id);
    await recite(NABA, 'GOOD', otherMosque.id);
    const former = await progress.execute(manager, student.id);
    const [juz1, juz30] = [mushaf.juzRange(1), mushaf.juzRange(30)];
    expect(former.sources).toEqual({ app: words([FATIHA]), paper: words([juz1]) });
    expect(former.memorizedWords).toBe(words([juz1]));
    expect(former.pages[603]).toBe('NONE');
    const current = await progress.execute(otherManager, student.id);
    expect(current.sources).toEqual({ app: words([FATIHA, NABA]), paper: words([juz1, juz30]) });
    expect(current.memorizedWords).toBe(words([juz1, juz30]));
  });

  it('404 STUDENT_NOT_FOUND for an unknown student; 403 NOT_ALLOWED for a stranger', async () => {
    const { progress, guardian, otherTeacher, student } = await setup();
    await expect(progress.execute(guardian, UNKNOWN_ID)).rejects.toMatchObject({
      code: 'STUDENT_NOT_FOUND',
    });
    await expect(progress.execute(otherTeacher, student.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
  });
});
