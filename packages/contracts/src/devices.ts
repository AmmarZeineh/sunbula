import { z } from 'zod';

export const devicePlatformSchema = z.enum(['ANDROID', 'IOS']);
export type DevicePlatform = z.infer<typeof devicePlatformSchema>;

/** An FCM registration token as the app received it. */
const deviceTokenSchema = z.string().trim().min(1).max(4096);

/**
 * POST /me/devices → 204. Registers the app install's push token for the caller; registering a
 * known token refreshes it, and a token another account had moves to the caller.
 */
export const registerDeviceRequestSchema = z.object({
  token: deviceTokenSchema,
  platform: devicePlatformSchema,
});
export type RegisterDeviceRequest = z.infer<typeof registerDeviceRequestSchema>;

/** DELETE /me/devices/:token → 204, also when the caller has no such token. */
export const deviceTokenParamsSchema = z.object({ token: deviceTokenSchema });
export type DeviceTokenParams = z.infer<typeof deviceTokenParamsSchema>;

/**
 * The FCM data payload of a push notification, for the app's deep link: the recitation for
 * RECITATION_RECORDED, the session for ABSENCE_RECORDED.
 */
export const pushDataSchema = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('RECITATION_RECORDED'),
    studentId: z.string(),
    recitationId: z.string(),
  }),
  z.object({
    type: z.literal('ABSENCE_RECORDED'),
    studentId: z.string(),
    sessionId: z.string(),
  }),
]);
export type PushData = z.infer<typeof pushDataSchema>;
