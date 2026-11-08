export type DevicePlatform = 'ANDROID' | 'IOS';

export interface DeviceRegistration {
  accountId: string;
  token: string;
  platform: DevicePlatform;
  lastSeenAt: Date;
}

/** Push tokens of app installs. Not business records: rows are deleted, not archived. */
export interface DeviceTokenRepository {
  /** Inserts the token, or updates its row: owner (the token may move accounts), platform, lastSeenAt. */
  register(registration: DeviceRegistration): Promise<void>;
  /** Deletes the token only when it belongs to the account. */
  removeOwned(accountId: string, token: string): Promise<void>;
  /** Deletes the tokens whoever owns them (FCM reported them unregistered). */
  removeTokens(tokens: readonly string[]): Promise<void>;
}

export const DEVICE_TOKEN_REPOSITORY = Symbol('DEVICE_TOKEN_REPOSITORY');
