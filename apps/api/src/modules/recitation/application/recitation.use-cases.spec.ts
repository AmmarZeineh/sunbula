jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { InMemoryRevisions, RecordingOutbox } from '../../../../test/support/attendance-fakes';
import { sharedMushafIndex } from '../../../../test/support/mushaf';
import {
  InMemoryRecitations,
  InMemorySessionCircles,
} from '../../../../test/support/recitation-fakes';
import { UNKNOWN_ID, studentsTestBed } from '../../../../test/support/students-test-bed';
import type { Actor } from '../../../shared/application/actor';
import { Recitation } from '../domain/recitation';
import { CorrectRecitationUseCase } from './correct-recitation.use-case';
import { GetRecitationUseCase } from './get-recitation.use-case';
import { ListRecitationsUseCase } from './list-recitations.use-case';
import { RecitationReader } from './recitation.reader';
import type { SubmitRecitationInput } from './submit-recitation.use-case';
import { SubmitRecitationUseCase } from './submit-recitation.use-case';

const KEY = '019a5000-0000-7000-8000-000000000001';
const OTHER_KEY = '019a5000-0000-7000-8000-000000000002';
const NABA = { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 40 } };

function submission(overrides: Partial<SubmitRecitationInput> = {}): SubmitRecitationInput {
  return {
    idempotencyKey: KEY,
    range: NABA,
    grade: 'VERY_GOOD',
    note: 'Good effort',
    mistakes: [
      { surah: 78, ayah: 2, word: 1, type: 'FORGOT' },
      { surah: 78, ayah: 10, word: 3, type: 'TAJWEED' },
    ],
    ...overrides,
  };
}

async function setup() {
  const bed = await studentsTestBed();
  const mushaf = sharedMushafIndex();
  bed.clock.set(new Date('2026-11-04T10:00:00Z'));
  const student = await bed.seedStudent(['+963944000100']);
  const sibling = await bed.seedStudent(['+963944000101']);
  const guardian: Actor = { accountId: await bed.accountIdOf('+963944000100') };
  const otherGuardian: Actor = { accountId: await bed.accountIdOf('+963944000101') };
  const recitations = new InMemoryRecitations();
  const sessions = new InMemorySessionCircles();
  const revisions = new InMemoryRevisions();
  const outbox = new RecordingOutbox();
  return {
    ...bed,
    mushaf,
    student,
    sibling,
    guardian,
    otherGuardian,
    recitations,
    sessions,
    revisions,
    outbox,
    submit: new SubmitRecitationUseCase(
      bed.access,
      bed.students,
      recitations,
      sessions,
      outbox,
      mushaf,
      bed.clock,
    ),
    correct: new CorrectRecitationUseCase(bed.access, recitations, revisions, mushaf, bed.clock),
    get: new GetRecitationUseCase(bed.access, recitations, mushaf),
    list: new ListRecitationsUseCase(bed.access, recitations, mushaf),
    reader: new RecitationReader(recitations),
    later(hours: number) {
      bed.clock.set(new Date(bed.clock.now().getTime() + hours * 3_600_000));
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

describe('recitation use cases', () => {
  describe('SubmitRecitationUseCase', () => {
    it("records the recitation with the student's circle and mosque, under the student lock", async () => {
      const { submit, recitations, outbox, students, student, teacherA, circleA, mosque, clock } =
        await setup();
      const { view, created } = await submit.execute(teacherA, student.id, submission());
      expect(created).toBe(true);
      expect(view.pages).toEqual([582, 583]);
      expect(view.recitation.toProps()).toMatchObject({
        idempotencyKey: KEY,
        studentId: student.id,
        circleId: circleA.id,
        mosqueId: mosque.id,
        sessionId: null,
        recordedBy: teacherA.accountId,
        recordedAt: clock.now(),
        grade: 'VERY_GOOD',
        note: 'Good effort',
      });
      expect(recitations.rows.size).toBe(1);
      expect(students.lockedIds).toContain(student.id);
      expect(outbox.events).toEqual([
        {
          type: 'RECITATION_RECORDED',
          payload: {
            recitationId: view.recitation.id,
            studentId: student.id,
            circleId: circleA.id,
            from: NABA.from,
            to: NABA.to,
            grade: 'VERY_GOOD',
          },
        },
      ]);
    });

    it("lets the mosque's manager record; refuses other teachers, managers and guardians", async () => {
      const { submit, student, manager, teacherB, otherManager, otherTeacher, guardian } =
        await setup();
      await expect(submit.execute(manager, student.id, submission())).resolves.toMatchObject({
        created: true,
      });
      for (const actor of [teacherB, otherManager, otherTeacher, guardian]) {
        await expect(
          submit.execute(actor, student.id, submission({ idempotencyKey: OTHER_KEY })),
        ).rejects.toMatchObject({ code: 'NOT_ALLOWED' });
      }
    });

    it('same idempotencyKey twice → one row, one outbox event, second call returns the same id', async () => {
      const { submit, recitations, outbox, student, teacherA } = await setup();
      const first = await submit.execute(teacherA, student.id, submission());
      const reordered = submission({
        note: '  Good effort ',
        mistakes: [...submission().mistakes].reverse(),
      });
      const second = await submit.execute(teacherA, student.id, reordered);
      expect(second.created).toBe(false);
      expect(second.view.recitation.id).toBe(first.view.recitation.id);
      expect(recitations.rows.size).toBe(1);
      expect(outbox.events).toHaveLength(1);
    });

    it('a retry of the original after a correction → the same recitation; the corrected content → 409', async () => {
      const { submit, correct, recitations, outbox, student, teacherA } = await setup();
      const first = await submit.execute(teacherA, student.id, submission());
      const corrected = { range: NABA, grade: 'REPEAT' as const, mistakes: [] };
      await correct.execute(teacherA, first.view.recitation.id, corrected);
      const retry = await submit.execute(teacherA, student.id, submission());
      expect(retry.created).toBe(false);
      expect(retry.view.recitation.id).toBe(first.view.recitation.id);
      expect(retry.view.recitation.grade).toBe('REPEAT');
      await expect(
        submit.execute(teacherA, student.id, submission({ ...corrected, note: null })),
      ).rejects.toMatchObject({ code: 'IDEMPOTENCY_KEY_REUSED' });
      expect(recitations.rows.size).toBe(1);
      expect(outbox.events).toHaveLength(1);
    });

    it('the same key with other content or for another student → 409 IDEMPOTENCY_KEY_REUSED', async () => {
      const { submit, recitations, outbox, student, sibling, teacherA } = await setup();
      await submit.execute(teacherA, student.id, submission());
      for (const [studentId, input] of [
        [student.id, submission({ grade: 'GOOD' })],
        [student.id, submission({ mistakes: [] })],
        [student.id, submission({ note: undefined })],
        [sibling.id, submission()],
      ] as const) {
        await expect(submit.execute(teacherA, studentId, input)).rejects.toMatchObject({
          code: 'IDEMPOTENCY_KEY_REUSED',
          kind: 'conflict',
        });
      }
      expect(recitations.rows.size).toBe(1);
      expect(outbox.events).toHaveLength(1);
    });

    it('a concurrent winner of the key is returned when it is the same submission', async () => {
      const { submit, recitations, outbox, student, teacherA, mushaf, clock, circleA, mosque } =
        await setup();
      const winner = Recitation.create(
        {
          ...submission(),
          studentId: student.id,
          circleId: circleA.id,
          mosqueId: mosque.id,
          sessionId: null,
          recordedBy: teacherA.accountId,
        },
        mushaf,
        clock,
      );
      recitations.beforeNextInsert = () => recitations.rows.set(winner.id, winner.toProps());
      const outcome = await submit.execute(teacherA, student.id, submission());
      expect(outcome).toMatchObject({ created: false });
      expect(outcome.view.recitation.id).toBe(winner.id);
      expect(recitations.rows.size).toBe(1);
      expect(outbox.events).toEqual([]);
    });

    it('a concurrent winner of the key for another student → 409 IDEMPOTENCY_KEY_REUSED', async () => {
      const { submit, recitations, student, sibling, teacherA, mushaf, clock, circleA, mosque } =
        await setup();
      const winner = Recitation.create(
        {
          ...submission(),
          studentId: sibling.id,
          circleId: circleA.id,
          mosqueId: mosque.id,
          sessionId: null,
          recordedBy: teacherA.accountId,
        },
        mushaf,
        clock,
      );
      recitations.beforeNextInsert = () => recitations.rows.set(winner.id, winner.toProps());
      await expect(submit.execute(teacherA, student.id, submission())).rejects.toMatchObject({
        code: 'IDEMPOTENCY_KEY_REUSED',
      });
    });

    it.each([
      [{ range: { from: { surah: 78, ayah: 10 }, to: { surah: 78, ayah: 1 } } }, 'INVALID_RANGE'],
      [{ range: { from: { surah: 2, ayah: 1 }, to: { surah: 2, ayah: 287 } } }, 'INVALID_AYAH'],
      [{ mistakes: [{ surah: 79, ayah: 1, word: 1, type: 'FORGOT' }] }, 'MISTAKE_OUTSIDE_RANGE'],
      [{ mistakes: [{ surah: 78, ayah: 1, word: 3, type: 'FORGOT' }] }, 'INVALID_WORD'],
      [
        {
          mistakes: [
            { surah: 78, ayah: 2, word: 1, type: 'FORGOT' },
            { surah: 78, ayah: 2, word: 1, type: 'PROMPTED' },
          ],
        },
        'DUPLICATE_MISTAKE',
      ],
    ] as const)('rejects %p with %s, storing and notifying nothing', async (overrides, code) => {
      const { submit, recitations, outbox, student, teacherA } = await setup();
      await expect(
        submit.execute(teacherA, student.id, submission(overrides)),
      ).rejects.toMatchObject({ code, kind: 'validation' });
      expect(recitations.rows.size).toBe(0);
      expect(outbox.events).toEqual([]);
    });

    it("keeps a session of the student's circle; another circle's or an unknown one → 400 SESSION_NOT_IN_CIRCLE", async () => {
      const { submit, sessions, student, teacherA, circleA, circleB } = await setup();
      const own = '019a5000-0000-7000-8000-0000000000aa';
      const otherCircles = '019a5000-0000-7000-8000-0000000000bb';
      sessions.circleOfSession.set(own, circleA.id);
      sessions.circleOfSession.set(otherCircles, circleB.id);
      for (const sessionId of [otherCircles, UNKNOWN_ID]) {
        await expect(
          submit.execute(teacherA, student.id, submission({ sessionId })),
        ).rejects.toMatchObject({ code: 'SESSION_NOT_IN_CIRCLE', kind: 'validation' });
      }
      const { view } = await submit.execute(teacherA, student.id, submission({ sessionId: own }));
      expect(view.recitation.toProps().sessionId).toBe(own);
    });

    it('refuses a deactivated student → 409 STUDENT_INACTIVE', async () => {
      const { submit, students, student, manager, clock } = await setup();
      const loaded = await students.findById(student.id);
      loaded?.deactivate(clock);
      if (loaded) await students.save(loaded);
      await expect(submit.execute(manager, student.id, submission())).rejects.toMatchObject({
        code: 'STUDENT_INACTIVE',
      });
    });

    it('refuses writes in a deactivated mosque → 409 MOSQUE_DEACTIVATED', async () => {
      const { submit, student, teacherA, deactivateMosque } = await setup();
      await deactivateMosque();
      await expect(submit.execute(teacherA, student.id, submission())).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });

    it('an unknown student → 404 STUDENT_NOT_FOUND', async () => {
      const { submit, teacherA } = await setup();
      await expect(submit.execute(teacherA, UNKNOWN_ID, submission())).rejects.toMatchObject({
        code: 'STUDENT_NOT_FOUND',
      });
    });
  });

  describe('CorrectRecitationUseCase', () => {
    const correction = {
      range: { from: { surah: 78, ayah: 1 }, to: { surah: 78, ayah: 30 } },
      grade: 'REPEAT' as const,
      mistakes: [{ surah: 78, ayah: 30, word: 1, type: 'HESITATION' as const }],
    };

    it('teacher corrects within 24h → revision; after 24h → 403 EDIT_WINDOW_CLOSED', async () => {
      const { submit, correct, recitations, revisions, student, teacherA, later, clock } =
        await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      later(24);
      const corrected = await correct.execute(teacherA, view.recitation.id, correction);
      expect(corrected.pages).toEqual([582]);
      expect(corrected.recitation.toProps()).toMatchObject({
        grade: 'REPEAT',
        note: null,
        updatedAt: clock.now(),
        mistakes: correction.mistakes,
      });
      expect(recitations.lockedIds).toEqual([view.recitation.id]);
      expect(revisions.rows).toEqual([
        {
          id: expect.any(String),
          entityType: 'RECITATION',
          entityId: view.recitation.id,
          editedBy: teacherA.accountId,
          editedAt: clock.now(),
          before: {
            from: NABA.from,
            to: NABA.to,
            grade: 'VERY_GOOD',
            note: 'Good effort',
            mistakes: submission().mistakes,
          },
          after: {
            from: correction.range.from,
            to: correction.range.to,
            grade: 'REPEAT',
            note: null,
            mistakes: correction.mistakes,
          },
        },
      ]);
      later(0.01);
      await expect(
        correct.execute(teacherA, view.recitation.id, { ...correction, grade: 'GOOD' }),
      ).rejects.toMatchObject({ code: 'EDIT_WINDOW_CLOSED', kind: 'forbidden' });
      expect(revisions.rows).toHaveLength(1);
    });

    it("the mosque's manager corrects any time; nobody else does", async () => {
      const {
        submit,
        correct,
        student,
        teacherA,
        teacherB,
        manager,
        otherManager,
        guardian,
        later,
      } = await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      for (const actor of [teacherB, otherManager, guardian]) {
        await expect(correct.execute(actor, view.recitation.id, correction)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
        });
      }
      later(24 * 30);
      await expect(correct.execute(manager, view.recitation.id, correction)).resolves.toBeDefined();
    });

    it('correction does not enqueue a notification', async () => {
      const { submit, correct, outbox, student, teacherA } = await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      outbox.events.length = 0;
      await correct.execute(teacherA, view.recitation.id, correction);
      expect(outbox.events).toEqual([]);
    });

    it('the same content again writes no revision', async () => {
      const { submit, correct, revisions, student, teacherA } = await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      const same = submission({ mistakes: [...submission().mistakes].reverse() });
      await correct.execute(teacherA, view.recitation.id, same);
      expect(revisions.rows).toEqual([]);
    });

    it('validates the replacement and changes nothing when invalid', async () => {
      const { submit, correct, recitations, revisions, student, teacherA } = await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      await expect(
        correct.execute(teacherA, view.recitation.id, {
          ...correction,
          mistakes: [{ surah: 78, ayah: 31, word: 1, type: 'FORGOT' }],
        }),
      ).rejects.toMatchObject({ code: 'MISTAKE_OUTSIDE_RANGE' });
      expect(recitations.rows.get(view.recitation.id)?.grade).toBe('VERY_GOOD');
      expect(revisions.rows).toEqual([]);
    });

    it('after a transfer the old mosque may still correct its own recitation', async () => {
      const { submit, correct, student, teacherA, manager, transferStudent, later } = await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      await transferStudent();
      await expect(
        correct.execute(teacherA, view.recitation.id, correction),
      ).resolves.toBeDefined();
      later(48);
      await expect(correct.execute(manager, view.recitation.id, correction)).resolves.toBeDefined();
    });

    it('refuses corrections in a deactivated mosque and unknown ids', async () => {
      const { submit, correct, student, manager, deactivateMosque } = await setup();
      const { view } = await submit.execute(manager, student.id, submission());
      await expect(correct.execute(manager, UNKNOWN_ID, correction)).rejects.toMatchObject({
        code: 'RECITATION_NOT_FOUND',
      });
      await deactivateMosque();
      await expect(correct.execute(manager, view.recitation.id, correction)).rejects.toMatchObject({
        code: 'MOSQUE_DEACTIVATED',
      });
    });
  });

  describe('GetRecitationUseCase', () => {
    it("shows the recitation to the student's guardian, teacher and manager; 403 to others", async () => {
      const { submit, get, student, teacherA, teacherB, manager, guardian, otherGuardian } =
        await setup();
      const { view } = await submit.execute(teacherA, student.id, submission());
      for (const actor of [guardian, teacherA, manager]) {
        const shown = await get.execute(actor, view.recitation.id);
        expect(shown.recitation.id).toBe(view.recitation.id);
        expect(shown.pages).toEqual([582, 583]);
      }
      for (const actor of [otherGuardian, teacherB]) {
        await expect(get.execute(actor, view.recitation.id)).rejects.toMatchObject({
          code: 'NOT_ALLOWED',
          kind: 'forbidden',
        });
      }
      await expect(get.execute(guardian, UNKNOWN_ID)).rejects.toMatchObject({
        code: 'RECITATION_NOT_FOUND',
      });
    });

    it('old mosque manager after transfer: sees the old recitation, not the new one', async () => {
      const { submit, get, student, teacherA, manager, otherTeacher, transferStudent } =
        await setup();
      const old = await submit.execute(teacherA, student.id, submission());
      await transferStudent();
      const fresh = await submit.execute(
        otherTeacher,
        student.id,
        submission({ idempotencyKey: OTHER_KEY }),
      );
      expect(fresh.view.recitation.toProps().mosqueId).not.toBe(old.view.recitation.mosqueId);
      await expect(get.execute(manager, old.view.recitation.id)).resolves.toBeDefined();
      await expect(get.execute(manager, fresh.view.recitation.id)).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });
  });

  describe('ListRecitationsUseCase', () => {
    async function seeded(count: number) {
      const ctx = await setup();
      const ids: string[] = [];
      for (let i = 0; i < count; i++) {
        const key = `019a5000-0000-7000-8000-${String(i).padStart(12, '0')}`;
        const { view } = await ctx.submit.execute(
          ctx.teacherA,
          ctx.student.id,
          submission({ idempotencyKey: key }),
        );
        ids.push(view.recitation.id);
        // Two recitations share each recordedAt, so the id breaks the tie.
        if (i % 2 === 1) ctx.later(1);
      }
      return { ...ctx, ids };
    }

    it('pages newest first by (recordedAt, id) with an opaque cursor', async () => {
      const { list, guardian, student, ids } = await seeded(5);
      const newest = [...ids].reverse();
      const first = await list.execute(guardian, student.id, { limit: 2 });
      expect(first.items.map((v) => v.recitation.id)).toEqual(newest.slice(0, 2));
      expect(first.nextCursor).toEqual(expect.any(String));
      const second = await list.execute(guardian, student.id, {
        limit: 2,
        cursor: first.nextCursor ?? '',
      });
      expect(second.items.map((v) => v.recitation.id)).toEqual(newest.slice(2, 4));
      const third = await list.execute(guardian, student.id, {
        limit: 2,
        cursor: second.nextCursor ?? '',
      });
      expect(third.items.map((v) => v.recitation.id)).toEqual(newest.slice(4));
      expect(third.nextCursor).toBeNull();
      expect(third.items[0]?.pages).toEqual([582, 583]);
    });

    it('a full last page has no next cursor', async () => {
      const { list, guardian, student } = await seeded(2);
      expect((await list.execute(guardian, student.id, { limit: 2 })).nextCursor).toBeNull();
    });

    it('rejects an unreadable cursor with 400 INVALID_CURSOR', async () => {
      const { list, guardian, student } = await seeded(1);
      for (const cursor of [
        'nope',
        Buffer.from('2026-11-04T10:00:00.000Z|x').toString('base64url'),
      ]) {
        await expect(
          list.execute(guardian, student.id, { limit: 2, cursor }),
        ).rejects.toMatchObject({ code: 'INVALID_CURSOR', kind: 'validation' });
      }
    });

    it('refuses who may not see the student; the old mosque sees only its recitations', async () => {
      const { list, submit, student, otherGuardian, manager, otherTeacher, transferStudent, ids } =
        await seeded(2);
      await expect(list.execute(otherGuardian, student.id, { limit: 20 })).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
      await transferStudent();
      await submit.execute(otherTeacher, student.id, submission({ idempotencyKey: OTHER_KEY }));
      const seen = await list.execute(manager, student.id, { limit: 20 });
      expect(seen.items.map((v) => v.recitation.id)).toEqual([...ids].reverse());
      const current = await list.execute(otherTeacher, student.id, { limit: 20 });
      expect(current.items).toHaveLength(3);
    });
  });

  describe('RecitationReader', () => {
    it('passing ranges skip REPEAT and come in mushaf order; last recitation time', async () => {
      const { submit, reader, student, teacherA, later, clock } = await setup();
      expect(await reader.lastRecitationAt(student.id)).toBeNull();
      expect(await reader.passingRanges(student.id)).toEqual([]);
      const ikhlas = { from: { surah: 112, ayah: 1 }, to: { surah: 112, ayah: 4 } };
      const fatiha = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };
      await submit.execute(teacherA, student.id, submission({ range: ikhlas, mistakes: [] }));
      later(1);
      await submit.execute(
        teacherA,
        student.id,
        submission({ idempotencyKey: OTHER_KEY, range: fatiha, mistakes: [] }),
      );
      later(1);
      await submit.execute(
        teacherA,
        student.id,
        submission({
          idempotencyKey: '019a5000-0000-7000-8000-000000000003',
          grade: 'REPEAT',
        }),
      );
      expect(await reader.passingRanges(student.id)).toEqual([fatiha, ikhlas]);
      expect(await reader.lastRecitationAt(student.id)).toEqual(clock.now());
    });

    it('narrows passing ranges to recitations made in the given mosques', async () => {
      const {
        submit,
        reader,
        student,
        teacherA,
        otherTeacher,
        mosque,
        otherMosque,
        transferStudent,
      } = await setup();
      const fatiha = { from: { surah: 1, ayah: 1 }, to: { surah: 1, ayah: 7 } };
      await submit.execute(teacherA, student.id, submission());
      await transferStudent();
      await submit.execute(
        otherTeacher,
        student.id,
        submission({ idempotencyKey: OTHER_KEY, range: fatiha, mistakes: [] }),
      );
      expect(await reader.passingRanges(student.id, { mosqueIds: [mosque.id] })).toEqual([NABA]);
      expect(await reader.passingRanges(student.id, { mosqueIds: [otherMosque.id] })).toEqual([
        fatiha,
      ]);
      expect(await reader.passingRanges(student.id, { mosqueIds: [] })).toEqual([]);
      expect(await reader.passingRanges(student.id)).toEqual([fatiha, NABA]);
      expect((await reader.mosqueIdsOfStudent(student.id)).sort()).toEqual(
        [mosque.id, otherMosque.id].sort(),
      );
    });
  });
});
