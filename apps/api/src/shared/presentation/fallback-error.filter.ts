import {
  Catch,
  HttpException,
  Logger,
  type ArgumentsHost,
  type ExceptionFilter,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import { isTransientDatabaseError } from '../infrastructure/prisma/transient-database-error';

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

/** The database was too busy (pool, transaction timeout, deadlock): retrying may succeed. */
const TRY_AGAIN: ErrorBody = {
  status: 503,
  code: 'TRY_AGAIN',
  message: 'The server is busy, try again',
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

/**
 * The status of an HttpException or of a client error made with http-errors (body-parser's 413),
 * which marks those `expose: true` with `statusCode === status`. Any other object carrying a
 * `status` (e.g. an HTTP client's error from a call we made) is not the client's fault: null.
 */
function httpStatusOf(error: unknown): number | null {
  if (error instanceof HttpException) return error.getStatus();
  if (typeof error !== 'object' || error === null) return null;
  const { status, statusCode, expose } = error as Record<string, unknown>;
  return typeof status === 'number' && statusCode === status && expose === true ? status : null;
}

function classify(error: unknown): ErrorBody {
  if (isTransientDatabaseError(error)) return TRY_AGAIN;
  const status = httpStatusOf(error);
  if (status === null || status < 400 || status >= 500) return INTERNAL_ERROR;
  return {
    status,
    ...(CLIENT_ERRORS[status] ?? { code: 'REQUEST_FAILED', message: 'The request failed' }),
  };
}

/**
 * Catches every error the specific filters leave (DomainError, request validation): framework
 * client errors keep their status with a stable code; a busy database (see
 * isTransientDatabaseError) is a 503 TRY_AGAIN; anything else is a 500 INTERNAL_ERROR. The
 * cause of a 5xx is logged, never sent. Every error response has the same body as a DomainError.
 */
@Catch()
export class FallbackErrorFilter implements ExceptionFilter {
  private readonly logger = new Logger('UnhandledError');

  catch(error: unknown, host: ArgumentsHost): void {
    const body = classify(error);
    const http = host.switchToHttp();
    if (body.status >= 500) {
      const request = http.getRequest<Request>();
      const described = error instanceof Error ? error : new Error(String(error));
      this.logger.error(
        `${request.method} ${request.originalUrl}: ${described.message}`,
        described.stack ?? '',
      );
    }
    http
      .getResponse<Response>()
      .status(body.status)
      .json({ error: { code: body.code, message: body.message } });
  }
}
