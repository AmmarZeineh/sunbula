import { loadConfig } from './config';

const valid = {
  JWT_SECRET: 'x'.repeat(32),
  INVITE_PEPPER: 'p'.repeat(16),
  APP_DOWNLOAD_URL: 'https://sunbula.example/app',
};

describe('loadConfig', () => {
  it('parses a valid environment with defaults: throttle 10, no FCM credentials, dispatch on', () => {
    expect(loadConfig(valid)).toEqual({
      jwtSecret: valid.JWT_SECRET,
      invitePepper: valid.INVITE_PEPPER,
      appDownloadUrl: valid.APP_DOWNLOAD_URL,
      authThrottleLimit: 10,
      firebaseServiceAccountJson: null,
      outboxDispatchEnabled: true,
      isProduction: false,
    });
  });

  it('isProduction only for NODE_ENV=production', () => {
    expect(loadConfig({ ...valid, NODE_ENV: 'production' }).isProduction).toBe(true);
    expect(loadConfig({ ...valid, NODE_ENV: 'development' }).isProduction).toBe(false);
  });

  it('reads the FCM service account and the outbox dispatch switch', () => {
    const config = loadConfig({
      ...valid,
      FIREBASE_SERVICE_ACCOUNT_JSON: '{"project_id":"p"}',
      OUTBOX_DISPATCH_ENABLED: 'false',
    });
    expect(config.firebaseServiceAccountJson).toBe('{"project_id":"p"}');
    expect(config.outboxDispatchEnabled).toBe(false);
  });

  it('treats an empty FIREBASE_SERVICE_ACCOUNT_JSON as unset', () => {
    expect(
      loadConfig({ ...valid, FIREBASE_SERVICE_ACCOUNT_JSON: '' }).firebaseServiceAccountJson,
    ).toBeNull();
  });

  it('rejects an OUTBOX_DISPATCH_ENABLED other than true/false', () => {
    expect(() => loadConfig({ ...valid, OUTBOX_DISPATCH_ENABLED: 'no' })).toThrow(
      /OUTBOX_DISPATCH_ENABLED/,
    );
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
