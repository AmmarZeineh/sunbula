import type {
  AccessReadPort,
  CircleAccess,
  MosqueAccessStatus,
} from '../../src/shared/application/access-read.port';
import type { MosqueRepository } from '../../src/modules/mosques/application/mosque.repository.port';
import { Mosque } from '../../src/modules/mosques/domain/mosque';

/** In-memory test doubles for mosques unit tests. Stores copies, like a database. */
export class InMemoryMosques implements MosqueRepository {
  readonly byId = new Map<string, Mosque>();

  async findById(id: string): Promise<Mosque | null> {
    const stored = this.byId.get(id);
    return stored ? Mosque.restore(stored.toProps()) : null;
  }
  async list(): Promise<Mosque[]> {
    return [...this.byId.values()].map((m) => Mosque.restore(m.toProps()));
  }
  async listActiveManagedBy(accountId: string): Promise<Mosque[]> {
    return (await this.list()).filter((m) => m.isActive && m.managerAccountId === accountId);
  }
  async save(mosque: Mosque): Promise<void> {
    this.byId.set(mosque.id, Mosque.restore(mosque.toProps()));
  }
}

/** AccessReadPort over a fixed admin list, an InMemoryMosques store and an optional circle lookup. */
export class FakeAccessRead implements AccessReadPort {
  constructor(
    private readonly admins: string[],
    private readonly mosques: InMemoryMosques = new InMemoryMosques(),
    private readonly circles: (circleId: string) => Promise<CircleAccess | null> = async () => null,
  ) {}
  async isPlatformAdmin(accountId: string): Promise<boolean> {
    return this.admins.includes(accountId);
  }
  async managerOf(mosqueId: string): Promise<string | null> {
    return (await this.mosques.findById(mosqueId))?.managerAccountId ?? null;
  }
  async mosqueStatus(mosqueId: string): Promise<MosqueAccessStatus | null> {
    return (await this.mosques.findById(mosqueId))?.status ?? null;
  }
  circle(circleId: string): Promise<CircleAccess | null> {
    return this.circles(circleId);
  }
}
