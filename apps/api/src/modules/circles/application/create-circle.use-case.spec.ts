jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { UNKNOWN_ID, circlesTestBed } from '../../../../test/support/circles-test-bed';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { CreateCircleUseCase } from './create-circle.use-case';

function setup() {
  const bed = circlesTestBed();
  const useCase = new CreateCircleUseCase(
    bed.access,
    bed.circles,
    bed.resolver,
    bed.profiles,
    bed.teacherAssignments,
    bed.clock,
  );
  return { ...bed, useCase };
}

const command = {
  name: ' Juz Amma ',
  teacherPhone: '0944 000 010',
  teacherName: ' Bilal Haddad ',
  scheduleDays: [4, 1],
};

describe('CreateCircleUseCase', () => {
  it('creates the teacher account and returns an invite for a new number', async () => {
    const { useCase, accounts, circles, invites, manager, mosque } = setup();
    const result = await useCase.execute(manager, mosque.id, command);

    const teacher = await accounts.findByPhone(PhoneNumber.parse('+963944000010'));
    expect(teacher?.fullName).toBe('Bilal Haddad');
    expect(result.circle.toProps()).toMatchObject({
      mosqueId: mosque.id,
      name: 'Juz Amma',
      teacherAccountId: teacher?.id,
      scheduleDays: [1, 4],
      status: 'ACTIVE',
    });
    expect(result.teacher).toEqual({
      accountId: teacher?.id,
      phone: '+963944000010',
      fullName: 'Bilal Haddad',
      hasPassword: false,
    });
    expect(result.invite?.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000010\?/);
    expect((await invites.findActiveByAccount(teacher?.id ?? ''))?.issuedBy).toBe(
      manager.accountId,
    );
    expect(await circles.findById(result.circle.id)).not.toBeNull();
  });

  it("starts the circle's teacher history with the teacher's open assignment", async () => {
    const { useCase, teacherAssignments, manager, mosque, clock } = setup();
    const result = await useCase.execute(manager, mosque.id, command);
    expect(teacherAssignments.historyOf(result.circle.id)).toEqual([
      {
        id: expect.any(String),
        circleId: result.circle.id,
        accountId: result.circle.teacherAccountId,
        startedAt: clock.now(),
        endedAt: null,
      },
    ]);
  });

  it("lets the manager be the teacher, without an invite or touching the manager's name", async () => {
    const { useCase, accounts, manager, mosque } = setup();
    (await accounts.findById(manager.accountId))?.rename('Ahmad Khalil');
    const result = await useCase.execute(manager, mosque.id, {
      ...command,
      teacherPhone: '+963944000001',
    });
    expect(result.circle.teacherAccountId).toBe(manager.accountId);
    expect(result).not.toHaveProperty('invite');
    expect((await accounts.findById(manager.accountId))?.fullName).toBe('Ahmad Khalil');
  });

  it('rejects another mosque’s manager, an unknown mosque and a deactivated mosque', async () => {
    const { useCase, accounts, circles, manager, otherManager, mosque, deactivateMosque } = setup();
    await expect(useCase.execute(otherManager, mosque.id, command)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    await expect(useCase.execute(manager, UNKNOWN_ID, command)).rejects.toMatchObject({
      code: 'MOSQUE_NOT_FOUND',
    });
    await deactivateMosque();
    await expect(useCase.execute(manager, mosque.id, command)).rejects.toMatchObject({
      code: 'MOSQUE_DEACTIVATED',
    });
    expect(circles.byId.size).toBe(0);
    expect(accounts.byId.size).toBe(2);
  });

  it('rejects an unparseable phone before creating any account', async () => {
    const { useCase, accounts, manager, mosque } = setup();
    await expect(
      useCase.execute(manager, mosque.id, { ...command, teacherPhone: '12345' }),
    ).rejects.toMatchObject({ code: 'INVALID_PHONE' });
    expect(accounts.byId.size).toBe(2);
  });

  it('rejects invalid schedule days', async () => {
    const { useCase, circles, manager, mosque } = setup();
    await expect(
      useCase.execute(manager, mosque.id, { ...command, scheduleDays: [7] }),
    ).rejects.toMatchObject({ code: 'INVALID_SCHEDULE_DAYS' });
    expect(circles.byId.size).toBe(0);
  });
});
