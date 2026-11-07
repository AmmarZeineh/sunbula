jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { studentsTestBed } from '../../../../test/support/students-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';

const guardians = (...phones: string[]) => phones.map((phone) => ({ phone, name: 'Fatima Saleh' }));

describe('CreateStudentUseCase', () => {
  it('lets the teacher add a student with guardians, inviting only accounts without a password', async () => {
    const { create, accounts, students, guardianships, circleA, teacherA, mosque } =
      await studentsTestBed();
    const active = accounts.add(PhoneNumber.parse('+963944000201'), 'hashed:pw');
    active.rename('Huda Saleh');

    const result = await create.execute(teacherA, circleA.id, {
      fullName: '  Omar  ',
      guardians: [
        { phone: '0944 000 200', name: ' Fatima Saleh ' },
        { phone: '+963944000201', name: 'Someone Else' },
      ],
    });
    const fresh = await accounts.findByPhone(PhoneNumber.parse('+963944000200'));
    expect(fresh?.fullName).toBe('Fatima Saleh');
    expect(active.fullName).toBe('Huda Saleh');

    expect(result.student.toProps()).toMatchObject({
      fullName: 'Omar',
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
      guardians: guardians('+963944000200'),
    });
    expect(student.currentCircleId).toBe(circleB.id);
  });

  it('collapses the same guardian number written differently into one guardian and one invite', async () => {
    const { create, accounts, guardianships, circleA, teacherA } = await studentsTestBed();
    const { student, invites } = await create.execute(teacherA, circleA.id, {
      fullName: 'Omar',
      guardians: [
        { phone: '0944 000 200', name: 'Fatima Saleh' },
        { phone: '+963 944 000 200', name: 'Second Name' },
        { phone: '00963944000200', name: 'Third Name' },
      ],
    });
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
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'NOT_ALLOWED', kind: 'forbidden' });
    expect(bed.students.rows.size).toBe(0);
    expect(bed.accounts.byId.size).toBe(accountsBefore);
  });

  it('refuses an archived circle (409) and a deactivated mosque (409)', async () => {
    const { create, circleA, circleB, teacherA, manager, archive, deactivateMosque } =
      await studentsTestBed();
    const body = { fullName: 'Omar', guardians: guardians('+963944000200') };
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
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'INVALID_STUDENT_NAME' });
    await expect(
      create.execute(teacherA, circleA.id, { fullName: 'Omar', guardians: guardians('123') }),
    ).rejects.toMatchObject({ code: 'INVALID_PHONE' });
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        guardians: [{ phone: '+963944000200', name: 'a'.repeat(121) }],
      }),
    ).rejects.toMatchObject({ code: 'INVALID_NAME' });
    await expect(
      create.execute(teacherA, circleA.id, {
        fullName: 'Omar',
        guardians: guardians(...[1, 2, 3, 4, 5].map((n) => `+96394400020${n}`)),
      }),
    ).rejects.toMatchObject({ code: 'TOO_MANY_GUARDIANS' });
  });

  it('answers CIRCLE_NOT_FOUND for an unknown circle', async () => {
    const { create, teacherA } = await studentsTestBed();
    await expect(
      create.execute(teacherA, '019a4f00-0000-7000-8000-000000000000', {
        fullName: 'Omar',
        guardians: guardians('+963944000200'),
      }),
    ).rejects.toMatchObject({ code: 'CIRCLE_NOT_FOUND' });
  });
});
