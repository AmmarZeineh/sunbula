import {
  adminMosqueStudentSchema,
  issuedInviteSchema,
  transferCodeResponseSchema,
  type AdminMosqueStudentResponse,
  type TransferCodeResponse,
  mosqueSchema,
  mosqueWithInviteResponseSchema,
  type AssignManagerRequest,
  type CreateMosqueRequest,
  type IssuedInviteResponse,
  type MosqueResponse,
  type MosqueWithInviteResponse,
} from 'contracts';
import { z } from 'zod';
import { api } from '../../core/api/client';

const base = '/admin/mosques';

export function listMosques(): Promise<MosqueResponse[]> {
  return api(base, { schema: z.array(mosqueSchema) });
}

export function createMosque(body: CreateMosqueRequest): Promise<MosqueWithInviteResponse> {
  return api(base, { method: 'POST', body, schema: mosqueWithInviteResponseSchema });
}

export function renameMosque(id: string, name: string): Promise<MosqueResponse> {
  return api(`${base}/${id}`, { method: 'PATCH', body: { name }, schema: mosqueSchema });
}

export function deactivateMosque(id: string): Promise<MosqueResponse> {
  return api(`${base}/${id}/deactivate`, { method: 'POST', schema: mosqueSchema });
}

export function reactivateMosque(id: string): Promise<MosqueResponse> {
  return api(`${base}/${id}/reactivate`, { method: 'POST', schema: mosqueSchema });
}

export function assignManager(
  id: string,
  body: AssignManagerRequest,
): Promise<MosqueWithInviteResponse> {
  return api(`${base}/${id}/manager`, {
    method: 'PUT',
    body,
    schema: mosqueWithInviteResponseSchema,
  });
}

export function inviteManager(id: string): Promise<IssuedInviteResponse> {
  return api(`${base}/${id}/manager/invite`, { method: 'POST', schema: issuedInviteSchema });
}

export function listMosqueStudents(id: string): Promise<AdminMosqueStudentResponse[]> {
  return api(`${base}/${id}/students`, { schema: z.array(adminMosqueStudentSchema) });
}

export function issueTransferCode(studentId: string): Promise<TransferCodeResponse> {
  return api(`/admin/students/${studentId}/transfer-codes`, {
    method: 'POST',
    schema: transferCodeResponseSchema,
  });
}
