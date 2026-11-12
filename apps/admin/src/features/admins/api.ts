import {
  addAdminResponseSchema,
  adminSchema,
  issuedInviteSchema,
  type AddAdminRequest,
  type AddAdminResponse,
  type AdminResponse,
  type IssuedInviteResponse,
} from 'contracts';
import { z } from 'zod';
import { api } from '../../core/api/client';

const base = '/admin/admins';

export function listAdmins(): Promise<AdminResponse[]> {
  return api(base, { schema: z.array(adminSchema) });
}

export function addAdmin(body: AddAdminRequest): Promise<AddAdminResponse> {
  return api(base, { method: 'POST', body, schema: addAdminResponseSchema });
}

export function inviteAdmin(accountId: string): Promise<IssuedInviteResponse> {
  return api(`${base}/${accountId}/invite`, { method: 'POST', schema: issuedInviteSchema });
}

export function revokeAdmin(accountId: string): Promise<void> {
  return api(`${base}/${accountId}/revoke`, { method: 'POST', schema: z.undefined() });
}
