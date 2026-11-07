import {
  Catch,
  HttpException,
  Logger,
  type ArgumentsHost,
  type ExceptionFilter,
} from '@nestjs/common';
import type { Response } from 'express';

interface ErrorBody {
  status: number;
  code: string;
  message: string;
}

const INTERNAL_ERROR: ErrorBody = {
  status: 500,
  code: 'INTERNAL_ERROR',
  message: 'Internal server error',
};

/**
 * Client errors raised by the framework, by status. Our code never throws HttpExceptions (it
 * throws DomainErrors, and request schemas fail as zod exceptions), so a 400 here is Nest's
 * mapping of a body that is not valid JSON or a URL with a broken percent-encoding: Nest keeps
 * only the parser's message, so the two cannot be told apart.
 */
const CLIENT_ERRORS: Record<number, Omit<ErrorBody, 'status'>> = {
  400: {
    code: 'MALFORMED_REQUEST',
    message: 'The request body is not valid JSON, or the URL is malformed',
  },
  404: { code: 'ROUTE_NOT_FOUND', message: 'Route not found' },
  405: { code: 'METHOD_NOT_ALLOWED', message: 'Method not allowed' },
  413: { code: 'PAYLOAD_TOO_LARGE', message: 'The request body is too large' },
  415: { code: 'UNSUPPORTED_MEDIA_TYPE', message: 'Unsupported media type' },
};

/** The status of an HttpException or of a body-parser (http-errors) error, e.g. 413. */
function httpStatusOf(error: unknown): number | null {
  if (error instanceof HttpException) return error.getStatus();
  if (typeof error !== 'object' || error === null) return null;
  const { status } = error as { status?: unknown };
  return typeof status === 'number' ? status : null;
}

function classify(error: unknown): ErrorBody {
  const status = httpStatusOf(error);
  if (status === null || status < 400 || status >= 500) return INTERNAL_ERROR;
  return {
    status,
    ...(CLIENT_ERRORS[status] ?? { code: 'REQUEST_FAILED', message: 'The request failed' }),
  };
}

/**
 * Catches every error the specific filters leave (DomainError, request validation): framework
 * client errors keep their status with a stable code; anything else is a 500 INTERNAL_ERROR
 * whose cause is logged, never sent. Every error response has the same body as a DomainError.
 */
@Catch()
export class FallbackErrorFilter implements ExceptionFilter {
  private readonly logger = new Logger('UnhandledError');

  catch(error: unknown, host: ArgumentsHost): void {
    const body = classify(error);
    if (body.status >= 500) {
      const described = error instanceof Error ? error : new Error(String(error));
      this.logger.error(described.message, described.stack ?? '');
    }
    host
      .switchToHttp()
      .getResponse<Response>()
      .status(body.status)
      .json({ error: { code: body.code, message: body.message } });
  }
}
