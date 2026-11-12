import {
  adminAccountSchema,
  issuedInviteSchema,
  type AdminAccountResponse,
  type IssuedInviteResponse,
} from 'contracts';
import { api } from '../../core/api/client';

export function findAccount(phone: string): Promise<AdminAccountResponse> {
  return api(`/admin/accounts?${new URLSearchParams({ phone })}`, { schema: adminAccountSchema });
}

export function inviteAccount(accountId: string): Promise<IssuedInviteResponse> {
  return api(`/admin/accounts/${accountId}/invite`, {
    method: 'POST',
    schema: issuedInviteSchema,
  });
}
