import { Catch, type ArgumentsHost, type ExceptionFilter } from '@nestjs/common';
import type { Response } from 'express';
import { ZodValidationException } from 'nestjs-zod';
import { ZodError } from 'zod';

function describe(error: unknown): string {
  if (!(error instanceof ZodError)) return 'Request validation failed';
  return error.issues
    .map((issue) => `${issue.path.length ? issue.path.join('.') : 'body'}: ${issue.message}`)
    .join('; ');
}

/** Maps request-schema failures to the standard error body: 400 VALIDATION_FAILED. */
@Catch(ZodValidationException)
export class ValidationErrorFilter implements ExceptionFilter<ZodValidationException> {
  catch(exception: ZodValidationException, host: ArgumentsHost): void {
    host
      .switchToHttp()
      .getResponse<Response>()
      .status(400)
      .json({ error: { code: 'VALIDATION_FAILED', message: describe(exception.getZodError()) } });
  }
}
