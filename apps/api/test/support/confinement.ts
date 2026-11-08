import type { InMemoryCircles } from './circle-fakes';
import type { InMemoryAccounts } from './identity-fakes';
import type { InMemoryMosques } from './mosque-fakes';
import type { InMemoryGuardianships, InMemoryStudents } from './student-fakes';

/** In-memory twin of PrismaAccessReadAdapter.accountIsStaff. */
export function isStaff(stores: {
  mosques: InMemoryMosques;
  circles: InMemoryCircles;
}): (accountId: string) => Promise<boolean> {
  return async (accountId) =>
    [...stores.mosques.byId.values()].some((m) => m.managerAccountId === accountId) ||
    [...stores.circles.byId.values()].some((c) => c.teacherAccountId === accountId);
}

/** In-memory twin of PrismaAccessReadAdapter.accountRolesConfinedToMosque. */
export function rolesConfinedToMosque(stores: {
  accounts: InMemoryAccounts;
  mosques: InMemoryMosques;
  circles: InMemoryCircles;
  students?: InMemoryStudents;
  guardianships?: InMemoryGuardianships;
}): (accountId: string, mosqueId: string) => Promise<boolean> {
  return async (accountId, mosqueId) => {
    const account = stores.accounts.byId.get(accountId);
    if (!account || account.isPlatformAdmin) return false;
    const managesElsewhere = [...stores.mosques.byId.values()].some(
      (m) => m.managerAccountId === accountId && m.id !== mosqueId,
    );
    const teachesElsewhere = [...stores.circles.byId.values()].some(
      (c) => c.teacherAccountId === accountId && c.mosqueId !== mosqueId,
    );
    const guardsElsewhere = [...(stores.guardianships?.rows.values() ?? [])].some(
      (g) =>
        g.accountId === accountId &&
        g.removedAt === null &&
        stores.students?.rows.get(g.studentId)?.currentMosqueId !== mosqueId,
    );
    return !managesElsewhere && !teachesElsewhere && !guardsElsewhere;
  };
}
