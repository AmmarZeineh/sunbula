import {
  type ArgumentsHost,
  BadRequestException,
  HttpException,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { FallbackErrorFilter } from './fallback-error.filter';

const prismaError = (code: string, meta?: Record<string, unknown>) =>
  new Prisma.PrismaClientKnownRequestError(`prisma ${code} db-internal`, {
    code,
    clientVersion: 'test',
    ...(meta && { meta }),
  });

function run(error: unknown) {
  const json = jest.fn();
  const status = jest.fn().mockReturnValue({ json });
  const host = {
    switchToHttp: () => ({
      getResponse: () => ({ status }),
      getRequest: () => ({ method: 'POST', originalUrl: '/api/v1/students/s-1/recitations' }),
    }),
  } as unknown as ArgumentsHost;
  new FallbackErrorFilter().catch(error, host);
  return { status, body: json.mock.calls[0]?.[0] as { error: { code: string; message: string } } };
}

describe('FallbackErrorFilter', () => {
  let logged: jest.SpyInstance;

  beforeEach(() => {
    logged = jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it.each([
    [new NotFoundException('Cannot GET /x'), 404, 'ROUTE_NOT_FOUND'],
    [new BadRequestException('Unexpected token'), 400, 'MALFORMED_REQUEST'],
    [new HttpException('Method Not Allowed', 405), 405, 'METHOD_NOT_ALLOWED'],
    [
      Object.assign(new Error('too large'), { status: 413, statusCode: 413, expose: true }),
      413,
      'PAYLOAD_TOO_LARGE',
    ],
    [new HttpException('Unsupported', 415), 415, 'UNSUPPORTED_MEDIA_TYPE'],
    [new HttpException('Teapot', 418), 418, 'REQUEST_FAILED'],
  ])('maps a framework client error (%s) to %i %s without logging', (error, code, errorCode) => {
    const { status, body } = run(error);
    expect(status).toHaveBeenCalledWith(code);
    expect(body.error.code).toBe(errorCode);
    expect(body.error.message).not.toMatch(/Cannot GET|Unexpected token|Teapot/);
    expect(logged).not.toHaveBeenCalled();
  });

  it.each([
    ['an Error', new Error('db-internal refused')],
    ['an HttpException 503', new HttpException('db-internal down', 503)],
    ['a thrown string', 'db-internal'],
    [
      'an HTTP client error carrying a 4xx status',
      Object.assign(new Error('fcm'), { status: 404 }),
    ],
    [
      'an unexposed http-errors 4xx',
      Object.assign(new Error('x'), { status: 400, statusCode: 400, expose: false }),
    ],
    ['null', null],
    ['a unique violation (P2002)', prismaError('P2002', { target: ['phone'] })],
    ['a raw query failure that is not a deadlock', prismaError('P2010', { code: '23505' })],
  ])('answers %s with 500 INTERNAL_ERROR and logs the cause', (_name, error) => {
    const { status, body } = run(error);
    expect(status).toHaveBeenCalledWith(500);
    expect(body).toEqual({ error: { code: 'INTERNAL_ERROR', message: 'Internal server error' } });
    expect(logged).toHaveBeenCalledTimes(1);
  });

  it.each([
    ['a connection pool timeout (P2024)', prismaError('P2024')],
    ['a transaction timeout or start timeout (P2028)', prismaError('P2028')],
    ['a write conflict or deadlock (P2034)', prismaError('P2034')],
    ['a deadlock in a raw query (P2010, 40P01)', prismaError('P2010', { code: '40P01' })],
    [
      'an unknown request error reporting 40P01',
      new Prisma.PrismaClientUnknownRequestError('db error: ERROR: deadlock detected (40P01)', {
        clientVersion: 'test',
      }),
    ],
  ])('answers %s with 503 TRY_AGAIN, logging the cause', (_name, error) => {
    const { status, body } = run(error);
    expect(status).toHaveBeenCalledWith(503);
    expect(body).toEqual({
      error: { code: 'TRY_AGAIN', message: 'The server is busy, try again' },
    });
    expect(body.error.message).not.toMatch(/db-internal|deadlock/);
    expect(logged).toHaveBeenCalledTimes(1);
  });

  it('logs the request, message and stack of an unexpected Error', () => {
    const error = new Error('db-internal refused');
    run(error);
    expect(logged).toHaveBeenCalledWith(
      'POST /api/v1/students/s-1/recitations: db-internal refused',
      error.stack,
    );
  });
});
