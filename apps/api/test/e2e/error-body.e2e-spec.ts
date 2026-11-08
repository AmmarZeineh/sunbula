import { Controller, Get, Logger } from '@nestjs/common';
import request from 'supertest';
import { Public } from '../../src/shared/presentation/public.decorator';
import { createTestApp, type TestApp } from '../support/test-app';

@Public()
@Controller('test-failures')
class FailingController {
  @Get('crash')
  crash(): never {
    throw new Error('connection to db-internal.example:5432 refused');
  }
}

/** Errors no use case raises still answer the standard `{ error: { code, message } }` body. */
describe('error body for failures outside the use cases', () => {
  let t: TestApp;
  const http = () => request(t.app.getHttpServer());

  beforeAll(async () => {
    t = await createTestApp({ controllers: [FailingController] });
  });

  afterAll(async () => {
    await t.close();
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('answers an unknown route with 404 ROUTE_NOT_FOUND', async () => {
    const r = await http().post('/api/v1/no-such-route').send({}).expect(404);
    expect(r.body).toEqual({ error: { code: 'ROUTE_NOT_FOUND', message: 'Route not found' } });
  });

  const MALFORMED = {
    error: {
      code: 'MALFORMED_REQUEST',
      message: 'The request body is not valid JSON, or the URL is malformed',
    },
  };

  it('answers a malformed JSON body with 400 MALFORMED_REQUEST', async () => {
    const r = await http()
      .post('/api/v1/auth/login')
      .set('Content-Type', 'application/json')
      .send('{"phone": "0944')
      .expect(400);
    expect(r.body).toEqual(MALFORMED);
  });

  it('answers a broken percent-encoding in the URL with 400 MALFORMED_REQUEST', async () => {
    const r = await http().get('/api/v1/students/%E0%A4%A').expect(400);
    expect(r.body).toEqual(MALFORMED);
  });

  it('answers a body over the size limit with 413 PAYLOAD_TOO_LARGE', async () => {
    const r = await http()
      .post('/api/v1/auth/login')
      .send({ phone: '0944123456', password: 'x'.repeat(200_000) })
      .expect(413);
    expect(r.body).toEqual({
      error: { code: 'PAYLOAD_TOO_LARGE', message: 'The request body is too large' },
    });
  });

  it('answers an unexpected error with 500 INTERNAL_ERROR, logs it, and leaks nothing', async () => {
    const logged = jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
    const r = await http().get('/api/v1/test-failures/crash').expect(500);
    expect(r.body).toEqual({ error: { code: 'INTERNAL_ERROR', message: 'Internal server error' } });
    expect(JSON.stringify(r.body)).not.toContain('db-internal');
    expect(logged).toHaveBeenCalledWith(
      expect.stringContaining('connection to db-internal.example:5432 refused'),
      expect.any(String),
    );
  });

  it('keeps the domain error codes', async () => {
    const r = await http().get('/api/v1/me').expect(401);
    expect(r.body.error.code).toBe('UNAUTHENTICATED');
    const invalid = await http().post('/api/v1/auth/login').send({}).expect(400);
    expect(invalid.body.error.code).toBe('VALIDATION_FAILED');
  });
});
