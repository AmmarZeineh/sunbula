import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import type { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import type { Account as AccountRow } from '@prisma/client';
import { validate as isUuid } from 'uuid';
import type { PhoneNumber } from '../../../shared/domain/phone-number';
import { newId } from '../../../shared/domain/ids';
import type { AccountRepository } from '../application/account.repository.port';
import { Account } from '../domain/account';

function toDomain(row: AccountRow): Account {
  return Account.restore({
    id: row.id,
    phone: row.phone,
    fullName: row.fullName,
    passwordHash: row.passwordHash,
    isPlatformAdmin: row.isPlatformAdmin,
    createdAt: row.createdAt,
  });
}

@Injectable()
export class PrismaAccountRepository implements AccountRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma>) {}

  async findByPhone(phone: PhoneNumber): Promise<Account | null> {
    const row = await this.txHost.tx.account.findUnique({ where: { phone: phone.e164 } });
    return row ? toDomain(row) : null;
  }

  async findByPhoneForUpdate(phone: PhoneNumber): Promise<Account | null> {
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Account" WHERE "phone" = ${phone.e164} FOR UPDATE`;
    const id = locked[0]?.id;
    return id ? this.findById(id) : null;
  }

  async findByIdForUpdate(id: string): Promise<Account | null> {
    if (!isUuid(id)) return null;
    const locked = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT "id" FROM "Account" WHERE "id" = ${id}::uuid FOR UPDATE`;
    return locked.length > 0 ? this.findById(id) : null;
  }

  async findById(id: string): Promise<Account | null> {
    const row = await this.txHost.tx.account.findUnique({ where: { id } });
    return row ? toDomain(row) : null;
  }

  async findByIds(ids: readonly string[]): Promise<Account[]> {
    // Malformed ids name nothing; avoids a 500 from the uuid column.
    const valid = ids.filter((id) => isUuid(id));
    if (valid.length === 0) return [];
    const rows = await this.txHost.tx.account.findMany({ where: { id: { in: valid } } });
    return rows.map(toDomain);
  }

  async upsertByPhone(phone: PhoneNumber): Promise<Account> {
    const row = await this.txHost.tx.account.upsert({
      where: { phone: phone.e164 },
      create: { id: newId(), phone: phone.e164 },
      update: {},
    });
    return toDomain(row);
  }

  async save(account: Account): Promise<void> {
    await this.txHost.tx.account.update({
      where: { id: account.id },
      data: {
        fullName: account.fullName,
        passwordHash: account.passwordHash,
        isPlatformAdmin: account.isPlatformAdmin,
      },
    });
  }
}
