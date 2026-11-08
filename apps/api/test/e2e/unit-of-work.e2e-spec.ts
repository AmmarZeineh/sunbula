import { Injectable } from '@nestjs/common';
import { TransactionHost, Transactional } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { newId } from '../../src/shared/domain/ids';
import { createTestApp, type TestApp } from '../support/test-app';

@Injectable()
class TestAccountService {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  @Transactional()
  async createAccount(phone: string, fail: boolean): Promise<void> {
    await this.txHost.tx.account.create({ data: { id: newId(), phone } });
    if (fail) throw new Error('boom');
  }
}

describe('unit of work', () => {
  let t: TestApp;
  let service: TestAccountService;
  beforeAll(async () => {
    t = await createTestApp({ providers: [TestAccountService] });
    service = t.app.get(TestAccountService);
  });
  afterAll(async () => {
    await t.close();
  });

  it('rolls back writes when the transactional method throws', async () => {
    await expect(service.createAccount('+963944000001', true)).rejects.toThrow('boom');
    expect(await t.prisma.account.findUnique({ where: { phone: '+963944000001' } })).toBeNull();
  });

  it('commits writes when the transactional method succeeds', async () => {
    await service.createAccount('+963944000002', false);
    expect(await t.prisma.account.findUnique({ where: { phone: '+963944000002' } })).not.toBeNull();
  });
});
