import {
  AccountByPhoneResolver,
  AccountProfiles,
  IssueInviteService,
} from '../../src/modules/identity';
import { Mosque } from '../../src/modules/mosques/domain/mosque';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import { PhoneNumber } from '../../src/shared/domain/phone-number';
import { FixedClock } from './fixed-clock';
import { InMemoryAccounts, InMemoryInvites } from './identity-fakes';
import { FakeAccessRead, InMemoryMosques } from './mosque-fakes';

export const ADMIN = { accountId: 'admin-id' };
export const NON_ADMIN = { accountId: 'someone-id' };

/** Wires mosques use cases against in-memory identity and mosque stores. */
export function mosquesTestBed() {
  const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const mosques = new InMemoryMosques();
  const access = new AccessPolicy(new FakeAccessRead([ADMIN.accountId], mosques));
  const issueInvite = new IssueInviteService(
    accounts,
    invites,
    { invitePepper: 'pepper', appDownloadUrl: 'https://sunbula.example/app' },
    clock,
  );
  const resolver = new AccountByPhoneResolver(accounts, issueInvite);
  const profiles = new AccountProfiles(accounts);

  async function seedMosque(name = 'Al-Noor', managerPhone = '+963944000001'): Promise<Mosque> {
    const manager = accounts.add(PhoneNumber.parse(managerPhone));
    const mosque = Mosque.create(name, manager.id, clock);
    await mosques.save(mosque);
    return mosque;
  }

  return {
    clock,
    accounts,
    invites,
    mosques,
    access,
    issueInvite,
    resolver,
    profiles,
    seedMosque,
  };
}
