import { createHash, timingSafeEqual } from 'node:crypto';
import {
  Controller,
  Headers,
  HttpCode,
  HttpStatus,
  Inject,
  NotFoundException,
  Post,
} from '@nestjs/common';
import { ApiExcludeController } from '@nestjs/swagger';
import { unauthenticatedError } from '../../../shared/domain/unauthenticated.error';
import { APP_CONFIG, type AppConfig } from '../../../shared/infrastructure/config';
import { Public } from '../../../shared/presentation/public.decorator';
import { OutboxDispatcher } from '../application/outbox-dispatcher';

/**
 * Delivers one batch of the notification outbox when an outside scheduler asks (every minute).
 * Serverless hosting runs no process between requests, so the 10-second interval of
 * OutboxDispatchScheduler cannot run there. Not part of the apps' contract (no OpenAPI entry).
 *
 * Exists only when OUTBOX_DISPATCH_SECRET is set (404 otherwise), and answers only to
 * `Authorization: Bearer <that secret>`; a user's access token is not accepted. Concurrent calls
 * are safe: claims keep dispatchers off each other's events.
 */
@Public()
@ApiExcludeController()
@Controller('internal/outbox')
export class OutboxDispatchController {
  private readonly secretDigest: Buffer | null;

  constructor(
    private readonly dispatcher: OutboxDispatcher,
    @Inject(APP_CONFIG) config: AppConfig,
  ) {
    this.secretDigest =
      config.outboxDispatchSecret === null ? null : digest(config.outboxDispatchSecret);
  }

  @Post('dispatch')
  @HttpCode(HttpStatus.NO_CONTENT)
  async dispatch(@Headers('authorization') authorization: string | undefined): Promise<void> {
    if (this.secretDigest === null) throw new NotFoundException();
    const [scheme, token] = (authorization ?? '').split(' ');
    // Digests have equal lengths, so the comparison takes the same time whatever was sent.
    if (scheme !== 'Bearer' || !token || !timingSafeEqual(digest(token), this.secretDigest)) {
      throw unauthenticatedError();
    }
    await this.dispatcher.tick();
  }
}

function digest(value: string): Buffer {
  return createHash('sha256').update(value).digest();
}
