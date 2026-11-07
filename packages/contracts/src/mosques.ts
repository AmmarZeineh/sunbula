import { z } from 'zod';
import { issuedInviteSchema, phoneSchema } from './common';

/** Trimmed, 1–120 characters (the API domain enforces the same rule). */
export const mosqueNameSchema = z.string().trim().min(1).max(120);

export const mosqueIdParamsSchema = z.object({ id: z.uuid() });
export type MosqueIdParams = z.infer<typeof mosqueIdParamsSchema>;

export const createMosqueRequestSchema = z.object({
  name: mosqueNameSchema,
  managerPhone: phoneSchema,
});
export type CreateMosqueRequest = z.infer<typeof createMosqueRequestSchema>;

export const renameMosqueRequestSchema = z.object({ name: mosqueNameSchema });
export type RenameMosqueRequest = z.infer<typeof renameMosqueRequestSchema>;

export const assignManagerRequestSchema = z.object({ managerPhone: phoneSchema });
export type AssignManagerRequest = z.infer<typeof assignManagerRequestSchema>;

export const mosqueStatusSchema = z.enum(['ACTIVE', 'DEACTIVATED']);
export type MosqueStatus = z.infer<typeof mosqueStatusSchema>;

export const mosqueSchema = z.object({
  id: z.string(),
  name: z.string(),
  status: mosqueStatusSchema,
  managerAccountId: z.string(),
  createdAt: z.string(),
  deactivatedAt: z.string().nullable(),
});
export type MosqueResponse = z.infer<typeof mosqueSchema>;

/** `invite` is present only when the manager account has no password yet. */
export const mosqueWithInviteResponseSchema = z.object({
  mosque: mosqueSchema,
  invite: issuedInviteSchema.optional(),
});
export type MosqueWithInviteResponse = z.infer<typeof mosqueWithInviteResponseSchema>;
