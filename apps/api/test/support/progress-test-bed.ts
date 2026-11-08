import { PaperHistoryReader } from '../../src/modules/paper-history';
import { PaperHistoryEntry } from '../../src/modules/paper-history/domain/paper-history-entry';
import type { AyahRange } from '../../src/modules/quran';
import { RecitationReader } from '../../src/modules/recitation';
import { Recitation } from '../../src/modules/recitation/domain/recitation';
import { newId } from '../../src/shared/domain/ids';
import type { Grade } from '../../src/shared/domain/labels.ar';
import { sharedMushafIndex } from './mushaf';
import { InMemoryPaperHistory } from './paper-history-fakes';
import { InMemoryRecitations } from './recitation-fakes';
import { studentsTestBed } from './students-test-bed';

/**
 * The students test bed plus in-memory recitations and paper history for one student of
 * circle A (guardian `guardian`), with readers over them and helpers that seed records made in
 * a given mosque (the student's first mosque by default).
 */
export async function progressTestBed() {
  const bed = await studentsTestBed();
  const mushaf = sharedMushafIndex();
  const recitations = new InMemoryRecitations();
  const paper = new InMemoryPaperHistory();
  const student = await bed.seedStudent(['+963944000100']);
  const guardian = { accountId: await bed.accountIdOf('+963944000100') };
  return {
    ...bed,
    mushaf,
    student,
    guardian,
    recitationReader: new RecitationReader(recitations),
    paperHistoryReader: new PaperHistoryReader(paper, mushaf),
    async recite(range: AyahRange, grade: Grade = 'GOOD', mosqueId = bed.mosque.id) {
      const recitation = Recitation.create(
        {
          idempotencyKey: newId(),
          studentId: student.id,
          circleId: bed.circleA.id,
          mosqueId,
          sessionId: null,
          recordedBy: bed.teacherA.accountId,
          range,
          grade,
          mistakes: [],
        },
        mushaf,
        bed.clock,
      );
      await recitations.insert(recitation);
    },
    async paperJuz(number: number, mosqueId = bed.mosque.id) {
      const entry = PaperHistoryEntry.record(
        {
          studentId: student.id,
          mosqueId,
          item: { kind: 'JUZ', number },
          enteredBy: bed.teacherA.accountId,
        },
        bed.clock,
      );
      await paper.save(entry);
    },
    /** Moves the student to the other mosque's circle, as a redeemed transfer does. */
    async transferStudent() {
      const loaded = await bed.students.findById(student.id);
      loaded?.transferTo(
        bed.otherMosque.id,
        { id: bed.otherCircle.id, mosqueId: bed.otherMosque.id, isActive: true },
        bed.clock,
      );
      if (loaded) await bed.students.save(loaded);
    },
  };
}
