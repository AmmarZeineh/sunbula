import type { ArgumentsHost } from '@nestjs/common';
import { ZodValidationException } from 'nestjs-zod';
import { z } from 'zod';
import { ValidationErrorFilter } from './validation-error.filter';

function run(exception: ZodValidationException) {
  const json = jest.fn();
  const status = jest.fn().mockReturnValue({ json });
  const host = {
    switchToHttp: () => ({ getResponse: () => ({ status }) }),
  } as unknown as ArgumentsHost;
  new ValidationErrorFilter().catch(exception, host);
  return { status, json };
}

describe('ValidationErrorFilter', () => {
  it('maps a zod failure to 400 VALIDATION_FAILED naming the invalid fields', () => {
    const result = z.object({ phone: z.string(), code: z.string() }).safeParse({ code: 1 });
    if (result.success) throw new Error('expected failure');
    const { status, json } = run(new ZodValidationException(result.error));
    expect(status).toHaveBeenCalledWith(400);
    const body = json.mock.calls[0]?.[0] as { error: { code: string; message: string } };
    expect(body.error.code).toBe('VALIDATION_FAILED');
    expect(body.error.message).toMatch(/phone: .*; code: /);
  });
});
