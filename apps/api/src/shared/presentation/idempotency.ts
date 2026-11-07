import { HttpStatus } from '@nestjs/common';
import type { Response } from 'express';

/**
 * For a POST that creates at most once per client-chosen idempotency key: 201 when this request
 * created the resource, 200 when it repeated an earlier request (the body is the original).
 * Pair with `@Res({ passthrough: true })`.
 */
export function setIdempotentStatus(response: Response, created: boolean): void {
  response.status(created ? HttpStatus.CREATED : HttpStatus.OK);
}
