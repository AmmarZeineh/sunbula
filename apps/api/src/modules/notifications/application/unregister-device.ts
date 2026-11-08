import { Inject, Injectable } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import {
  DEVICE_TOKEN_REPOSITORY,
  type DeviceTokenRepository,
} from './device-token.repository.port';

/** Stops pushes to one of the caller's devices (sign-out). Another account's token is untouched. */
@Injectable()
export class UnregisterDeviceUseCase {
  constructor(@Inject(DEVICE_TOKEN_REPOSITORY) private readonly devices: DeviceTokenRepository) {}

  async execute(actor: Actor, token: string): Promise<void> {
    await this.devices.removeOwned(actor.accountId, token);
  }
}
