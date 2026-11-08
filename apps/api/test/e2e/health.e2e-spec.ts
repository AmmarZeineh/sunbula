import request from 'supertest';
import { createTestApp, type TestApp } from '../support/test-app';

describe('health', () => {
  let t: TestApp;
  beforeAll(async () => {
    t = await createTestApp();
  });
  afterAll(async () => {
    await t.close();
  });

  it('GET /api/v1/health returns ok', async () => {
    await request(t.app.getHttpServer()).get('/api/v1/health').expect(200, { status: 'ok' });
  });
});
