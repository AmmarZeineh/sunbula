import { loadConfig } from './config';

const valid = {
  JWT_SECRET: 'x'.repeat(32),
  INVITE_PEPPER: 'p'.repeat(16),
};

describe('loadConfig', () => {
  it('parses a valid environment with defaults: throttles 10 and 5, no proxy, no FCM, dispatch on', () => {
    expect(loadConfig(valid)).toEqual({
      jwtSecret: valid.JWT_SECRET,
      invitePepper: valid.INVITE_PEPPER,
      authThrottleLimit: 10,
      authPhoneThrottleLimit: 5,
      trustProxy: false,
      dbTransactionTimeoutMs: 15_000,
      dbTransactionMaxWaitMs: 5_000,
      firebaseServiceAccountJson: null,
      outboxDispatchEnabled: true,
      outboxDispatchSecret: null,
      isProduction: false,
    });
  });

  it('reads OUTBOX_DISPATCH_SECRET; empty means unset; shorter than 32 characters is refused', () => {
    const secret = 's'.repeat(32);
    expect(loadConfig({ ...valid, OUTBOX_DISPATCH_SECRET: secret }).outboxDispatchSecret).toBe(
      secret,
    );
    expect(loadConfig({ ...valid, OUTBOX_DISPATCH_SECRET: '' }).outboxDispatchSecret).toBeNull();
    expect(() => loadConfig({ ...valid, OUTBOX_DISPATCH_SECRET: 's'.repeat(31) })).toThrow(
      /OUTBOX_DISPATCH_SECRET/,
    );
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

  it('coerces AUTH_THROTTLE_LIMIT and AUTH_PHONE_THROTTLE_LIMIT', () => {
    const config = loadConfig({
      ...valid,
      AUTH_THROTTLE_LIMIT: '25',
      AUTH_PHONE_THROTTLE_LIMIT: '3',
    });
    expect(config.authThrottleLimit).toBe(25);
    expect(config.authPhoneThrottleLimit).toBe(3);
  });

  it('coerces DB_TX_TIMEOUT_MS and DB_TX_MAX_WAIT_MS and refuses zero', () => {
    const config = loadConfig({ ...valid, DB_TX_TIMEOUT_MS: '20000', DB_TX_MAX_WAIT_MS: '1000' });
    expect(config.dbTransactionTimeoutMs).toBe(20_000);
    expect(config.dbTransactionMaxWaitMs).toBe(1_000);
    expect(() => loadConfig({ ...valid, DB_TX_TIMEOUT_MS: '0' })).toThrow(/DB_TX_TIMEOUT_MS/);
  });

  it.each([
    ['true', true],
    ['false', false],
    ['0', 0],
    ['1', 1],
    ['2', 2],
  ] as const)('reads TRUST_PROXY=%s as %p', (raw, expected) => {
    expect(loadConfig({ ...valid, TRUST_PROXY: raw }).trustProxy).toBe(expected);
  });

  it.each(['yes', 'loopback', '-1', '1.5', ''])('rejects TRUST_PROXY=%p', (raw) => {
    expect(() => loadConfig({ ...valid, TRUST_PROXY: raw })).toThrow(/TRUST_PROXY/);
  });

  it('needs no download link', () => {
    expect(loadConfig({ ...valid, APP_DOWNLOAD_URL: undefined })).not.toHaveProperty(
      'appDownloadUrl',
    );
  });

  it.each(['JWT_SECRET', 'INVITE_PEPPER'] as const)('fails when %s is missing', (key) => {
    expect(() => loadConfig({ ...valid, [key]: undefined })).toThrow(key);
  });

  it('rejects a short JWT secret without echoing it', () => {
    expect(() => loadConfig({ ...valid, JWT_SECRET: 'short-secret' })).toThrow(/JWT_SECRET/);
    expect(() => loadConfig({ ...valid, JWT_SECRET: 'short-secret' })).not.toThrow(/short-secret/);
  });
});
