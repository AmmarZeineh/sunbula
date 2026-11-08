import type { Role, RoleSource } from './role-source';
import { RoleSourceRegistry } from './role-source.registry';

const source = (roles: Role[]): RoleSource => ({ listRoles: async () => roles });

describe('RoleSourceRegistry', () => {
  it('lists no roles when no source is registered', async () => {
    await expect(new RoleSourceRegistry().listRoles('acc')).resolves.toEqual([]);
  });

  it('concatenates the roles of every source in registration order', async () => {
    const registry = new RoleSourceRegistry();
    const manager: Role = {
      role: 'MANAGER',
      mosqueId: 'm1',
      mosqueName: 'Al-Noor',
      activeCircleCount: 1,
      activeStudentCount: 2,
    };
    registry.register(source([{ role: 'ADMIN' }]));
    registry.register(source([]));
    registry.register(source([manager]));
    await expect(registry.listRoles('acc')).resolves.toEqual([
      { role: 'ADMIN' },
      manager,
    ]);
  });

  it('passes the account id to each source', async () => {
    const registry = new RoleSourceRegistry();
    const seen: string[] = [];
    registry.register({
      listRoles: async (accountId) => {
        seen.push(accountId);
        return [];
      },
    });
    await registry.listRoles('acc-1');
    expect(seen).toEqual(['acc-1']);
  });
});
