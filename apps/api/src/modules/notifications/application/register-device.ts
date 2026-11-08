import { Inject, Injectable } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import {
  DEVICE_TOKEN_REPOSITORY,
  type DevicePlatform,
  type DeviceTokenRepository,
} from './device-token.repository.port';

/**
 * Registers the caller's app install for push notifications. Idempotent: registering a known
 * token refreshes it, and a token another account registered moves to the caller (the device
 * changed hands or accounts, and only its current account may receive its pushes).
 */
@Injectable()
export class RegisterDeviceUseCase {
  constructor(
    @Inject(DEVICE_TOKEN_REPOSITORY) private readonly devices: DeviceTokenRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async execute(actor: Actor, device: { token: string; platform: DevicePlatform }): Promise<void> {
    await this.devices.register({
      accountId: actor.accountId,
      token: device.token,
      platform: device.platform,
      lastSeenAt: this.clock.now(),
    });
  }
}
