import { loadConfig } from './config';

const valid = {
  JWT_SECRET: 'x'.repeat(32),
  INVITE_PEPPER: 'p'.repeat(16),
  APP_DOWNLOAD_URL: 'https://sunbula.example/app',
};

describe('loadConfig', () => {
  it('parses a valid environment and defaults the auth throttle to 10', () => {
    expect(loadConfig(valid)).toEqual({
      jwtSecret: valid.JWT_SECRET,
      invitePepper: valid.INVITE_PEPPER,
      appDownloadUrl: valid.APP_DOWNLOAD_URL,
      authThrottleLimit: 10,
    });
  });

  it('coerces AUTH_THROTTLE_LIMIT', () => {
    expect(loadConfig({ ...valid, AUTH_THROTTLE_LIMIT: '25' }).authThrottleLimit).toBe(25);
  });

  it.each(['JWT_SECRET', 'INVITE_PEPPER', 'APP_DOWNLOAD_URL'] as const)(
    'fails when %s is missing',
    (key) => {
      expect(() => loadConfig({ ...valid, [key]: undefined })).toThrow(key);
    },
  );

  it('rejects a short JWT secret without echoing it', () => {
    expect(() => loadConfig({ ...valid, JWT_SECRET: 'short-secret' })).toThrow(/JWT_SECRET/);
    expect(() => loadConfig({ ...valid, JWT_SECRET: 'short-secret' })).not.toThrow(/short-secret/);
  });
});
