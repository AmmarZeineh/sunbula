import {
  type ArgumentsHost,
  BadRequestException,
  HttpException,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { FallbackErrorFilter } from './fallback-error.filter';

function run(error: unknown) {
  const json = jest.fn();
  const status = jest.fn().mockReturnValue({ json });
  const host = {
    switchToHttp: () => ({ getResponse: () => ({ status }) }),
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
    [Object.assign(new Error('too large'), { status: 413 }), 413, 'PAYLOAD_TOO_LARGE'],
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
    ['null', null],
  ])('answers %s with 500 INTERNAL_ERROR and logs the cause', (_name, error) => {
    const { status, body } = run(error);
    expect(status).toHaveBeenCalledWith(500);
    expect(body).toEqual({ error: { code: 'INTERNAL_ERROR', message: 'Internal server error' } });
    expect(logged).toHaveBeenCalledTimes(1);
  });

  it('logs the message and stack of an unexpected Error', () => {
    const error = new Error('db-internal refused');
    run(error);
    expect(logged).toHaveBeenCalledWith('db-internal refused', error.stack);
  });
});
