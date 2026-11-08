jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { asNew, studentsTestBed } from '../../../../test/support/students-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { MoveStudentUseCase } from './move-student.use-case';

const guardians = (...phones: string[]) => phones.map((phone) => ({ phone, name: 'Fatima Saleh' }));

describe('CreateStudentUseCase', () => {
  it('lets the teacher add a student with guardians, inviting only accounts without a password', async () => {
    const { create, accounts, students, guardianships, circleA, teacherA, mosque } =
      await studentsTestBed();
    const active = accounts.add(PhoneNumber.parse('+963944000201'), 'hashed:pw');
    active.rename('Huda Saleh');

    const result = asNew(
      await create.execute(teacherA, circleA.id, {
        fullName: '  Omar  ',
        gender: 'MALE',
        guardians: [
          { phone: '0944 000 200', name: ' Fatima Saleh ' },
          { phone: '+963944000201', name: 'Someone Else' },
        ],
      }),
    );
    const fresh = await accounts.findByPhone(PhoneNumber.parse('+963944000200'));
    expect(fresh?.fullName).toBe('Fatima Saleh');
    expect(active.fullName).toBe('Huda Saleh');

    expect(result.student.toProps()).toMatchObject({
      fullName: 'Omar',
      gender: 'MALE',
      status: 'ACTIVE',
      currentCircleId: circleA.id,
      currentMosqueId: mosque.id,
    });
    expect(result.invites.map((i) => i.phone)).toEqual(['+963944000200', '+963944000201']);
    expect(result.invites[0]?.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000200\?/);
    expect(result.invites[1]).toEqual({ phone: '+963944000201' });
    expect(await guardianships.countActive(result.student.id)).toBe(2);
    expect(students.enrollmentsOf(result.student.id)).toEqual([
      expect.objectContaining({ circleId: circleA.id, mosqueId: mosque.id, endedAt: null }),
    ]);
  });

  it('lets the mosque manager add a student to any of its circles', async () => {
    const { create, circleB, manager } = await studentsTestBed();
    const { student } = await create.execute(manager, circleB.id, {
      fullName: 'Ali',
      gender: 'MALE',
      guardians: guardians('+963944000200'),
    });
    expect(student.currentCircleId).toBe(circleB.id);
  });

  it('collapses the same guardian number written differently into one guardian and one invite', async () => {
    const { create, accounts, guardianships, circleA, teacherA } = await studentsTestBed();
    const { student, invites } = asNew(
      await create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [
          { phone: '0944 000 200', name: 'Fatima Saleh' },
          { phone: '+963 944 000 200', name: 'Second Name' },
          { phone: '00963944000200', name: 'Third Name' },
        ],
      }),
    );
    expect(invites).toHaveLength(1);
    const account = await accounts.findByPhone(PhoneNumber.parse('+963944000200'));
    expect(account?.fullName).toBe('Fatima Saleh');
    expect(await guardianships.countActive(student.id)).toBe(1);
  });

  it.each([
    ['teacher of another circle in the mosque', 'teacherB'],
    ['teacher in another mosque', 'otherTeacher'],
    ['manager of another mosque', 'otherManager'],
  ] as const)('forbids the %s (403) and writes nothing', async (_who, key) => {
    const bed = await studentsTestBed();
    const accountsBefore = bed.accounts.byId.size;
    await expect(
      bed.create.execute(bed[key], bed.circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'NOT_ALLOWED', kind: 'forbidden' });
    expect(bed.students.rows.size).toBe(0);
    expect(bed.accounts.byId.size).toBe(accountsBefore);
  });

  it('refuses an archived circle (409) and a deactivated mosque (409)', async () => {
    const { create, circleA, circleB, teacherA, manager, archive, deactivateMosque } =
      await studentsTestBed();
    const body = {
      fullName: 'Omar',
      gender: 'MALE' as const,
      guardians: guardians('+963944000200'),
    };
    await archive(circleA);
    await expect(create.execute(teacherA, circleA.id, body)).rejects.toMatchObject({
      code: 'CIRCLE_ARCHIVED',
    });
    await deactivateMosque();
    await expect(create.execute(manager, circleB.id, body)).rejects.toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
    });
  });

  it('validates the name and the guardian numbers', async () => {
    const { create, circleA, teacherA } = await studentsTestBed();
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: ' ',
        gender: 'MALE',
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'INVALID_STUDENT_NAME' });
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: guardians('123'),
      }),
    ).rejects.toMatchObject({ code: 'INVALID_PHONE' });
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: [{ phone: '+963944000200', name: 'a'.repeat(121) }],
      }),
    ).rejects.toMatchObject({ code: 'INVALID_NAME' });
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: guardians(...[1, 2, 3, 4, 5].map((n) => `+96394400020${n}`)),
      }),
    ).rejects.toMatchObject({ code: 'TOO_MANY_GUARDIANS' });
  });

  it('answers CIRCLE_NOT_FOUND for an unknown circle', async () => {
    const { create, teacherA } = await studentsTestBed();
    await expect(
      create.execute(teacherA, '019a4f00-0000-7000-8000-000000000000', {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'CIRCLE_NOT_FOUND' });
  });

  it('locks the guardian accounts in E.164 order and answers in request order', async () => {
    const { create, accounts, circleA, teacherA } = await studentsTestBed();
    const before = accounts.lockedIds.length;
    const { invites } = asNew(
      await create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        gender: 'MALE',
        guardians: guardians('+963944000209', '+963944000201', '+963944000205'),
      }),
    );
    expect(invites.map((i) => i.phone)).toEqual([
      '+963944000209',
      '+963944000201',
      '+963944000205',
    ]);
    const idOf = async (phone: string) =>
      (await accounts.findByPhone(PhoneNumber.parse(phone)))?.id;
    const locked = [...new Set(accounts.lockedIds.slice(before))];
    expect(locked).toEqual([
      await idOf('+963944000201'),
      await idOf('+963944000205'),
      await idOf('+963944000209'),
    ]);
  });

  describe('with an idempotency key', () => {
    const KEY = '019a5100-0000-7000-8000-000000000001';
    const body = (overrides: object = {}) => ({
      fullName: 'Omar',
      gender: 'MALE' as const,
      guardians: guardians('0944 000 200', '+963944000201'),
      idempotencyKey: KEY,
      ...overrides,
    });

    it('creates once: a retry with the same body returns the first student and writes nothing', async () => {
      const { create, students, guardianships, invites, circleA, teacherA } =
        await studentsTestBed();
      const first = asNew(await create.execute(teacherA, circleA.id, body()));
      expect(first.created).toBe(true);
      expect(first.invites.every((i) => i.invite !== undefined)).toBe(true);
      const invitesBefore = invites.byId.size;

      const retry = await create.execute(teacherA, circleA.id, {
        ...body(),
        // The same request, as typed differently by the client: same numbers, same names.
        guardians: guardians('+963 944 000 200', '00963944000201'),
      });

      expect(retry.created).toBe(false);
      expect(retry.student.toProps()).toEqual(first.student.toProps());
      // Codes are shown once: the replay names the guardians without repeating any code.
      expect(retry).toEqual({
        created: false,
        student: retry.student,
        guardianPhones: ['+963944000200', '+963944000201'],
      });
      expect(students.rows.size).toBe(1);
      expect(await guardianships.countActive(first.student.id)).toBe(2);
      expect(invites.byId.size).toBe(invitesBefore);
      expect([...invites.byId.values()].filter((i) => !i.revokedAt)).toHaveLength(2);
    });

    it.each([
      ['another name', { fullName: 'Ali' }],
      ['another gender', { gender: 'FEMALE' }],
      ['other guardians', { guardians: guardians('+963944000202') }],
      ['another guardian name', { guardians: [{ phone: '0944 000 200', name: 'Other' }] }],
    ])('refuses the key with %s → 409 IDEMPOTENCY_KEY_REUSED', async (_what, overrides) => {
      const { create, students, circleA, teacherA } = await studentsTestBed();
      await create.execute(teacherA, circleA.id, body());
      await expect(create.execute(teacherA, circleA.id, body(overrides))).rejects.toMatchObject({
        code: 'IDEMPOTENCY_KEY_REUSED',
        kind: 'conflict',
      });
      expect(students.rows.size).toBe(1);
    });

    it('refuses the key in another circle → 409 IDEMPOTENCY_KEY_REUSED', async () => {
      const { create, circleA, circleB, manager } = await studentsTestBed();
      await create.execute(manager, circleA.id, body());
      await expect(create.execute(manager, circleB.id, body())).rejects.toMatchObject({
        code: 'IDEMPOTENCY_KEY_REUSED',
      });
    });

    it('still checks access on a retry', async () => {
      const { create, circleA, teacherA, teacherB } = await studentsTestBed();
      await create.execute(teacherA, circleA.id, body());
      await expect(create.execute(teacherB, circleA.id, body())).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });

    it("answers a late retry only to who still sees the student's current placement", async () => {
      const bed = await studentsTestBed();
      const { create, circleA, circleB, teacherA, manager } = bed;
      const first = await create.execute(teacherA, circleA.id, body());
      await new MoveStudentUseCase(bed.access, bed.students, bed.circles, bed.clock).execute(
        manager,
        first.student.id,
        circleB.id,
      );
      // Teacher A still teaches circle A, but no longer the student: as for a recitation retry.
      await expect(create.execute(teacherA, circleA.id, body())).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
        kind: 'forbidden',
      });
      await expect(create.execute(manager, circleA.id, body())).resolves.toMatchObject({
        created: false,
        student: expect.objectContaining({ currentCircleId: circleB.id }),
      });
    });

    it('answers a raced key from the winner only to who still sees the student', async () => {
      const bed = await studentsTestBed();
      const { create, creationKeys, circleA, circleB, teacherA, manager } = bed;
      const winner = await create.execute(teacherA, circleA.id, body());
      await new MoveStudentUseCase(bed.access, bed.students, bed.circles, bed.clock).execute(
        manager,
        winner.student.id,
        circleB.id,
      );
      creationKeys.hideNextLookup = true;
      await expect(create.execute(teacherA, circleA.id, body())).rejects.toMatchObject({
        code: 'NOT_ALLOWED',
      });
    });

    it('answers a key raced by a concurrent request from the winner', async () => {
      const { create, creationKeys, circleA, teacherA } = await studentsTestBed();
      const winner = await create.execute(teacherA, circleA.id, body());
      // The losing request looked the key up before the winner committed.
      creationKeys.hideNextLookup = true;
      const loser = await create.execute(teacherA, circleA.id, body());
      expect(loser.created).toBe(false);
      expect(loser.student.id).toBe(winner.student.id);

      creationKeys.hideNextLookup = true;
      await expect(
        create.execute(teacherA, circleA.id, body({ fullName: 'Ali' })),
      ).rejects.toMatchObject({ code: 'IDEMPOTENCY_KEY_REUSED' });
    });

    it('without a key, every request creates a student', async () => {
      const { create, students, circleA, teacherA } = await studentsTestBed();
      const plain = {
        fullName: 'Omar',
        gender: 'MALE' as const,
        guardians: guardians('+963944000200'),
      };
      expect((await create.execute(teacherA, circleA.id, plain)).created).toBe(true);
      expect((await create.execute(teacherA, circleA.id, plain)).created).toBe(true);
      expect(students.rows.size).toBe(2);
    });
  });
});
