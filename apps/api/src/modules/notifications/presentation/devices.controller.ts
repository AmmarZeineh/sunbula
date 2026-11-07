import { Body, Controller, Delete, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { RegisterDeviceUseCase } from '../application/register-device';
import { UnregisterDeviceUseCase } from '../application/unregister-device';
import { DeviceTokenParamsDto, RegisterDeviceDto } from './devices.dto';

/** The caller's push-notification devices. */
@ApiTags('devices')
@ApiBearerAuth('bearer')
@Controller('me/devices')
export class DevicesController {
  constructor(
    private readonly registerDevice: RegisterDeviceUseCase,
    private readonly unregisterDevice: UnregisterDeviceUseCase,
  ) {}

  @Post()
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  async register(@CurrentActor() actor: Actor, @Body() body: RegisterDeviceDto): Promise<void> {
    await this.registerDevice.execute(actor, body);
  }

  @Delete(':token')
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  async unregister(
    @CurrentActor() actor: Actor,
    @Param() params: DeviceTokenParamsDto,
  ): Promise<void> {
    await this.unregisterDevice.execute(actor, params.token);
  }
}
