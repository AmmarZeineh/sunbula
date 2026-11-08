jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { sharedMushafIndex } from '../../../../test/support/mushaf';
import { InMemoryPaperHistory } from '../../../../test/support/paper-history-fakes';
import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import { FixedClock } from '../../../../test/support/fixed-clock';
import type { Actor } from '../../../shared/application/actor';
import { PaperHistoryEntry } from '../domain/paper-history-entry';
import type { PaperHistoryItem } from '../domain/paper-history-item';
import { ListPaperHistoryUseCase } from './list-paper-history.use-case';
import { PaperHistoryReader } from './paper-history.reader';
import { RecordPaperHistoryUseCase } from './record-paper-history.use-case';
import { RevokePaperHistoryEntryUseCase } from './revoke-paper-history-entry.use-case';

const JUZ_30: PaperHistoryItem = { kind: 'JUZ', number: 30 };
const AL_BAQARAH: PaperHistoryItem = { kind: 'SURAH', number: 2 };

async function setup() {
  const bed = await studentsTestBed();
  const mushaf = sharedMushafIndex();
  const entries = new InMemoryPaperHistory();
  const record = new RecordPaperHistoryUseCase(
    bed.access,
    bed.students,
    entries,
    mushaf,
    bed.clock,
  );
  const student = await bed.seedStudent(['+963944000100']);
  const guardian: Actor = { accountId: await bed.accountIdOf('+963944000100') };
  return {
    ...bed,
    entries,
    record,
    student,
    guardian,
    list: new ListPaperHistoryUseCase(bed.access, entries),
    revoke: new RevokePaperHistoryEntryUseCase(bed.access, bed.students, entries, bed.clock),
    reader: new PaperHistoryReader(entries, mushaf),
    /** An entry made while the student was in `mosqueId` (e.g. before a transfer). */
    async seedEntry(mosqueId: string, item: PaperHistoryItem = JUZ_30) {
      const entry = PaperHistoryEntry.record(
        { studentId: student.id, mosqueId, item, enteredBy: UNKNOWN_ID },
        bed.clock,
      );
      await entries.save(entry);
      return entry;
    },
    async deactivateStudent() {
      const loaded = await bed.students.findById(student.id);
      loaded?.deactivate(bed.clock);
      if (loaded) await bed.students.save(loaded);
    },
  };
}

describe('paper history use cases', () => {
  describe('RecordPaperHistoryUseCase', () => {
    it("records each item active, snapshotting the student's mosque, under the student lock", async () => {
      const { record, entries, students, student, teacherA, mosque, clock } = await setup();
      const created = await record.execute(teacherA, student.id, [JUZ_30, AL_BAQARAH]);
      expect(created.map((e) => e.toProps())).toEqual([
        expect.objectContaining({ ...JUZ_30, mosqueId: mosque.id, enteredBy: teacherA.accountId }),
        expect.objectContaining({ ...AL_BAQARAH, enteredAt: clock.now(), revokedAt: null }),
      ]);
      expect(entries.rows.size).toBe(2);
      expect(students.lockedIds).toContain(student.id);
    });

    it('lets the manager record too', async () => {
      const { record, student, manager } = await setup();
      await expect(record.execute(manager, student.id, [JUZ_30])).resolves.toHaveLength(1);
    });

    it.each([
      [{ kind: 'JUZ', number: 31 }, 'INVALID_JUZ'],
      [{ kind: 'SURAH', number: 115 }, 'INVALID_SURAH'],
    ] as const)('rejects %p with %s and stores nothing', async (item, code) => {
      const { record, entries, student, teacherA } = await setup();
      await expect(record.execute(teacherA, student.id, [JUZ_30, item])).rejects.toMatchObject({
        code,
        kind: 'validation',
      });
      expect(entries.rows.size).toBe(0);
    });

    it('ignores an item that already has an active entry (idempotent retry)', async () => {
      const { record, entries, student, teacherA } = await setup();
      const [first] = await record.execute(teacherA, student.id, [JUZ_30]);
      const again = await record.execute(teacherA, student.id, [JUZ_30, AL_BAQARAH]);
      expect(again.map((e) => e.id)).toEqual([first?.id, expect.any(String)]);
      expect(entries.rows.size).toBe(2);
    });

    it('collapses an item repeated within one request', async () => {
      const { record, entries, student, teacherA } = await setup();
      const created = await record.execute(teacherA, student.id, [JUZ_30, JUZ_30, AL_BAQARAH]);
      expect(created).toHaveLength(2);
      expect(entries.rows.size).toBe(2);
    });

    it('records a revoked item again as a new active entry', async () => {
      const { record, revoke, entries, student, teacherA } = await setup();
      const [first] = await record.execute(teacherA, student.id, [JUZ_30]);
      await revoke.execute(teacherA, first?.id ?? '');
      const [second] = await record.execute(teacherA, student.id, [JUZ_30]);
      expect(second?.id).not.toBe(first?.id);
      expect(entries.rows.size).toBe(2);
    });

    it('forbids teachers of other circles and mosques, and guardians', async () => {
      const { record, student, teacherB, otherTeacher, otherManager, guardian } = await setup();
      for (const actor of [teacherB, otherTeacher, otherManager, guardian]) {
        await expect(record.execute(actor, student.id, [JUZ_30])).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
    });

    it('answers 404 for an unknown student', async () => {
      const { record, teacherA } = await setup();
      await expect(record.execute(teacherA, UNKNOWN_ID, [JUZ_30])).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });

    it('refuses an inactive student → STUDENT_INACTIVE', async () => {
      const { record, student, manager, deactivateStudent } = await setup();
      await deactivateStudent();
      await expect(record.execute(manager, student.id, [JUZ_30])).rejects.toMatchObject({
        code: 'STUDENT_INACTIVE',
      });
    });

    it('refuses writes in a deactivated mosque → MOSQUE_DEACTIVATED', async () => {
      const { record, mosques, mosque, student, teacherA } = await setup();
      const stored = await mosques.findById(mosque.id);
      stored?.deactivate(new FixedClock(new Date('2026-11-07T11:00:00Z')));
      if (stored) await mosques.save(stored);
      await expect(record.execute(teacherA, student.id, [JUZ_30])).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });
  });

  describe('ListPaperHistoryUseCase', () => {
    it('lists active and revoked entries, oldest first, to the guardian and the teacher', async () => {
      const { record, revoke, list, student, teacherA, guardian } = await setup();
      const [juz, surah] = await record.execute(teacherA, student.id, [JUZ_30, AL_BAQARAH]);
      await revoke.execute(teacherA, surah?.id ?? '');
      for (const actor of [guardian, teacherA]) {
        const listed = await list.execute(actor, student.id);
        expect(listed.map((e) => [e.id, e.isActive])).toEqual([
          [juz?.id, true],
          [surah?.id, false],
        ]);
      }
    });

    it("shows a former mosque's manager only the entries made in that mosque", async () => {
      const { list, students, student, seedEntry, mosque, otherMosque, otherCircle, otherManager } =
        await setup();
      students.enrollments.set('past', {
        id: '00000000-0000-7000-8000-000000000001',
        studentId: student.id,
        circleId: otherCircle.id,
        mosqueId: otherMosque.id,
        startedAt: new Date('2026-01-01T00:00:00Z'),
        endedAt: new Date('2026-06-01T00:00:00Z'),
      });
      const old = await seedEntry(otherMosque.id, JUZ_30);
      await seedEntry(mosque.id, AL_BAQARAH);
      const listed = await list.execute(otherManager, student.id);
      expect(listed.map((e) => e.id)).toEqual([old.id]);
    });

    it('forbids outsiders and answers 404 for an unknown student', async () => {
      const { list, student, otherTeacher, teacherB } = await setup();
      for (const actor of [otherTeacher, teacherB]) {
        await expect(list.execute(actor, student.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      await expect(list.execute(teacherB, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });
  });

  describe('RevokePaperHistoryEntryUseCase', () => {
    it('revokes once; a repeat keeps the first time and author', async () => {
      const { record, revoke, student, teacherA, manager, clock, students } = await setup();
      const [entry] = await record.execute(teacherA, student.id, [JUZ_30]);
      const revoked = await revoke.execute(teacherA, entry?.id ?? '');
      expect(revoked.toProps()).toMatchObject({
        revokedAt: clock.now(),
        revokedBy: teacherA.accountId,
      });
      clock.set(new Date('2026-11-08T10:00:00Z'));
      const again = await revoke.execute(manager, entry?.id ?? '');
      expect(again.toProps()).toEqual(revoked.toProps());
      expect(students.lockedIds.filter((id) => id === student.id).length).toBeGreaterThan(2);
    });

    it('answers 404 PAPER_HISTORY_ENTRY_NOT_FOUND for an unknown entry', async () => {
      const { revoke, teacherA } = await setup();
      await expect(revoke.execute(teacherA, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'PAPER_HISTORY_ENTRY_NOT_FOUND',
      });
    });

    it('forbids other teachers and guardians', async () => {
      const { revoke, seedEntry, mosque, teacherB, otherManager, guardian } = await setup();
      const entry = await seedEntry(mosque.id);
      for (const actor of [teacherB, otherManager, guardian]) {
        await expect(revoke.execute(actor, entry.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
    });

    it('refuses an entry made in another mosque (before a transfer) → NOT_ALLOWED', async () => {
      const { revoke, entries, seedEntry, otherMosque, manager } = await setup();
      const entry = await seedEntry(otherMosque.id);
      await expect(revoke.execute(manager, entry.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      expect(entries.rows.get(entry.id)?.revokedAt).toBeNull();
    });

    it('refuses when the student is inactive → STUDENT_INACTIVE', async () => {
      const { revoke, seedEntry, mosque, manager, deactivateStudent } = await setup();
      const entry = await seedEntry(mosque.id);
      await deactivateStudent();
      await expect(revoke.execute(manager, entry.id)).rejects.toMatchObject({
        code: 'STUDENT_INACTIVE',
      });
    });
  });

  describe('PaperHistoryReader.activeRanges', () => {
    it('returns the ranges of active entries in mushaf order, excluding revoked ones', async () => {
      const { record, revoke, reader, student, teacherA } = await setup();
      const created = await record.execute(teacherA, student.id, [
        JUZ_30,
        { kind: 'SURAH', number: 18 },
        AL_BAQARAH,
      ]);
      await revoke.execute(teacherA, created[1]?.id ?? '');
      expect(await reader.activeRanges(student.id)).toEqual([
        { from: { surah: 2, ayah: 1 }, to: { surah: 2, ayah: 286 } },
        { from: { surah: 78, ayah: 1 }, to: { surah: 114, ayah: 6 } },
      ]);
    });

    it('is empty for a student without paper history', async () => {
      const { reader, student } = await setup();
      expect(await reader.activeRanges(student.id)).toEqual([]);
    });

    it('narrows to entries made in the given mosques; lists the mosques of active entries', async () => {
      const { reader, student, mosque, otherMosque, seedEntry, revoke, teacherA } = await setup();
      await seedEntry(otherMosque.id, JUZ_30);
      const baqarah = await seedEntry(mosque.id, AL_BAQARAH);
      const juz30 = { from: { surah: 78, ayah: 1 }, to: { surah: 114, ayah: 6 } };
      expect(await reader.activeRanges(student.id, { mosqueIds: [otherMosque.id] })).toEqual([
        juz30,
      ]);
      expect(await reader.activeRanges(student.id, { mosqueIds: [] })).toEqual([]);
      expect((await reader.mosqueIdsOfStudent(student.id)).sort()).toEqual(
        [mosque.id, otherMosque.id].sort(),
      );
      await revoke.execute(teacherA, baqarah.id);
      expect(await reader.mosqueIdsOfStudent(student.id)).toEqual([otherMosque.id]);
    });
  });
});
