import { AccountByPhoneResolver, IssueInviteService } from '../../src/modules/identity';
import { Circle } from '../../src/modules/circles/domain/circle';
import { Mosque } from '../../src/modules/mosques/domain/mosque';
import { AccessPolicy } from '../../src/shared/application/access-policy';
import { PhoneNumber } from '../../src/shared/domain/phone-number';
import { InMemoryCircles } from './circle-fakes';
import { FixedClock } from './fixed-clock';
import { InMemoryAccounts, InMemoryInvites } from './identity-fakes';
import { FakeAccessRead, InMemoryMosques } from './mosque-fakes';

export const UNKNOWN_ID = '019a4f00-0000-7000-8000-000000000000';

/** Wires circles use cases against in-memory identity, mosque and circle stores. */
export function circlesTestBed() {
  const clock = new FixedClock(new Date('2026-11-07T10:00:00Z'));
  const accounts = new InMemoryAccounts();
  const invites = new InMemoryInvites();
  const mosques = new InMemoryMosques();
  const circles = new InMemoryCircles(mosques);
  const access = new AccessPolicy(new FakeAccessRead([], mosques, (id) => circles.access(id)));
  const issueInvite = new IssueInviteService(
    accounts,
    invites,
    { invitePepper: 'pepper', appDownloadUrl: 'https://sunbula.example/app' },
    clock,
  );
  const resolver = new AccountByPhoneResolver(accounts, issueInvite);

  // The manager has a password, so placing them as a teacher issues no invite.
  const managerAccount = accounts.add(PhoneNumber.parse('+963944000001'), 'hashed:pw');
  const otherManagerAccount = accounts.add(PhoneNumber.parse('+963944000002'), 'hashed:pw');
  const manager = { accountId: managerAccount.id };
  const otherManager = { accountId: otherManagerAccount.id };
  const mosque = Mosque.create('Al-Noor', managerAccount.id, clock);
  const otherMosque = Mosque.create('Al-Huda', otherManagerAccount.id, clock);
  for (const m of [mosque, otherMosque]) mosques.byId.set(m.id, Mosque.restore(m.toProps()));

  async function seedCircle(name = 'Juz Amma', teacherPhone = '+963944000010'): Promise<Circle> {
    const teacher = await accounts.upsertByPhone(PhoneNumber.parse(teacherPhone));
    const circle = Circle.create(
      { mosqueId: mosque.id, name, teacherAccountId: teacher.id, scheduleDays: [0, 2] },
      clock,
    );
    await circles.save(circle);
    return circle;
  }

  async function deactivateMosque(): Promise<void> {
    mosque.deactivate(clock);
    await mosques.save(mosque);
  }

  return {
    clock,
    accounts,
    invites,
    mosques,
    circles,
    access,
    issueInvite,
    resolver,
    manager,
    otherManager,
    mosque,
    otherMosque,
    seedCircle,
    deactivateMosque,
  };
}
