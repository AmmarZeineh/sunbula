import { NestFactory } from '@nestjs/core';
import request from 'supertest';
import { createTestApp, type TestApp } from '../support/test-app';

/**
 * The serverless entry (src/serverless.ts): a request handler that boots the API on its first
 * request and reuses it afterwards, configured like main.ts.
 */
describe('serverless handler', () => {
  let t: TestApp;
  let handler: typeof import('../../src/serverless').default;
  const create = jest.spyOn(NestFactory, 'create');

  beforeAll(async () => {
    // A migrated database; createTestApp points DATABASE_URL at it.
    t = await createTestApp();
    handler = (await import('../../src/serverless')).default;
  });
  afterAll(async () => {
    create.mockRestore();
    await t.close();
  });

  it('serves the API under /api/v1', async () => {
    const r = await request(handler).get('/api/v1/health').expect(200);
    expect(r.body).toEqual({ status: 'ok' });
  });

  it('applies the shared configuration: validation and the uniform error body', async () => {
    const r = await request(handler).post('/api/v1/auth/login').send({}).expect(400);
    expect(r.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('boots the app once and reuses it across requests', async () => {
    await Promise.all([1, 2, 3].map(() => request(handler).get('/api/v1/health').expect(200)));
    expect(create).toHaveBeenCalledTimes(1);
  });
});
