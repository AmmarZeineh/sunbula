import type { ArgumentsHost } from '@nestjs/common';
import { DomainError } from '../domain/domain-error';
import { DomainErrorFilter } from './error.filter';

function run(error: DomainError) {
  const json = jest.fn();
  const status = jest.fn().mockReturnValue({ json });
  const host = {
    switchToHttp: () => ({ getResponse: () => ({ status }) }),
  } as unknown as ArgumentsHost;
  new DomainErrorFilter().catch(error, host);
  return { status, json };
}

describe('DomainErrorFilter', () => {
  it('maps forbidden to 403 with code', () => {
    const { status, json } = run(new DomainError('NOT_ALLOWED', 'nope', 'forbidden'));
    expect(status).toHaveBeenCalledWith(403);
    expect(json).toHaveBeenCalledWith({ error: { code: 'NOT_ALLOWED', message: 'nope' } });
  });
  it.each([
    ['validation', 400],
    ['not_found', 404],
    ['forbidden', 403],
    ['conflict', 409],
    ['unauthorized', 401],
    ['rate_limited', 429],
  ] as const)('maps %s to %i', (kind, code) => {
    expect(run(new DomainError('X', 'm', kind)).status).toHaveBeenCalledWith(code);
  });
});
