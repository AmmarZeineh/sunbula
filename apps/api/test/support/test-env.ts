// Configuration for every e2e test file (see src/shared/infrastructure/config.ts).
process.env['JWT_SECRET'] ??= 'test-jwt-secret-that-is-at-least-32-characters';
process.env['INVITE_PEPPER'] ??= 'test-invite-pepper-0123456789';
process.env['APP_DOWNLOAD_URL'] ??= 'https://sunbula.example/app';
// Auth e2e files call /auth/* far more than 10 times; auth-throttle.e2e-spec.ts restores 10.
process.env['AUTH_THROTTLE_LIMIT'] ??= '1000';
// Tests drive OutboxDispatcher.tick() directly instead of the 10-second interval.
process.env['OUTBOX_DISPATCH_ENABLED'] ??= 'false';
