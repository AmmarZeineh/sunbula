import { InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AccountProfiles } from './account-profiles';

function setup() {
  const accounts = new InMemoryAccounts();
  const named = accounts.add(PhoneNumber.parse('+963944000001'));
  named.rename('Ahmad');
  const unnamed = accounts.add(PhoneNumber.parse('+963944000002'));
  return { named, unnamed, profiles: new AccountProfiles(accounts) };
}

describe('AccountProfiles', () => {
  it('byId returns the phone and the name (null when unset)', async () => {
    const { named, unnamed, profiles } = setup();
    expect(await profiles.byId(named.id)).toEqual({
      accountId: named.id,
      phone: '+963944000001',
      fullName: 'Ahmad',
      hasPassword: false,
    });
    expect((await profiles.byId(unnamed.id)).fullName).toBeNull();
  });

  it('attach pairs every item with its account, in order, repeats included', async () => {
    const { named, unnamed, profiles } = setup();
    const items = [{ by: unnamed.id }, { by: named.id }, { by: unnamed.id }];
    const pairs = await profiles.attach(items, (i) => i.by);
    expect(pairs.map(([item, p]) => [item, p.phone])).toEqual([
      [items[0], '+963944000002'],
      [items[1], '+963944000001'],
      [items[2], '+963944000002'],
    ]);
  });

  it('fails loudly for an account that does not exist', async () => {
    const { profiles } = setup();
    await expect(profiles.byId('unknown')).rejects.toThrow(/unknown/);
    await expect(profiles.attach([{ by: 'unknown' }], (i) => i.by)).rejects.toThrow(/unknown/);
  });
});
