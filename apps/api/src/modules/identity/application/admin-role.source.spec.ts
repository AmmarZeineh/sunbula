import { InMemoryAccounts } from '../../../../test/support/identity-fakes';
import { PhoneNumber } from '../../../shared/domain/phone-number';
import { AdminRoleSource } from './admin-role.source';

describe('AdminRoleSource', () => {
  it('returns ADMIN for a platform admin and nothing otherwise', async () => {
    const accounts = new InMemoryAccounts();
    const admin = accounts.add(PhoneNumber.parse('+963944000001'));
    admin.promoteToPlatformAdmin();
    const member = accounts.add(PhoneNumber.parse('+963944000002'));
    const source = new AdminRoleSource(accounts);

    await expect(source.listRoles(admin.id)).resolves.toEqual([{ role: 'ADMIN' }]);
    await expect(source.listRoles(member.id)).resolves.toEqual([]);
    await expect(source.listRoles('unknown')).resolves.toEqual([]);
  });
});
