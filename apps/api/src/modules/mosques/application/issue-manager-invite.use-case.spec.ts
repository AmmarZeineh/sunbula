jest.mock('@nestjs-cls/transactional', () => ({ Transactional: () => () => undefined }));

import { ADMIN, NON_ADMIN, mosquesTestBed } from '../../../../test/support/mosques-test-bed';
import { IssueManagerInviteUseCase } from './issue-manager-invite.use-case';

const UNKNOWN = '019a4f00-0000-7000-8000-000000000000';

describe('IssueManagerInviteUseCase', () => {
  it('issues a fresh invite for the current manager, revoking the previous one', async () => {
    const { access, mosques, issueInvite, invites, seedMosque } = mosquesTestBed();
    const mosque = await seedMosque('Al-Noor', '+963944000001');
    const useCase = new IssueManagerInviteUseCase(access, mosques, issueInvite);

    const first = await useCase.execute(ADMIN, mosque.id);
    const second = await useCase.execute(ADMIN, mosque.id);
    expect(second.whatsappUrl).toMatch(/^https:\/\/wa\.me\/963944000001\?/);
    expect(second.code).not.toBe(first.code);
    const open = [...invites.byId.values()].filter((i) => !i.revokedAt);
    expect(open).toHaveLength(1);
    expect(open[0]?.issuedBy).toBe(ADMIN.accountId);
  });

  it('answers MOSQUE_NOT_FOUND for an unknown id and NOT_ALLOWED for a non-admin', async () => {
    const { access, mosques, issueInvite, invites, seedMosque } = mosquesTestBed();
    const mosque = await seedMosque();
    const useCase = new IssueManagerInviteUseCase(access, mosques, issueInvite);
    await expect(useCase.execute(ADMIN, UNKNOWN)).rejects.toMatchObject({
      code: 'MOSQUE_NOT_FOUND',
    });
    await expect(useCase.execute(NON_ADMIN, mosque.id)).rejects.toMatchObject({
      code: 'NOT_ALLOWED',
    });
    expect(invites.byId.size).toBe(0);
  });
});
