import { Body, Controller, Get, HttpCode, HttpStatus, Patch, Post } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ChangePasswordUseCase } from '../application/change-password.use-case';
import { GetMeUseCase } from '../application/get-me.use-case';
import { UpdateMeUseCase } from '../application/update-me.use-case';
import { ChangePasswordDto, type MeResponseDto, UpdateMeDto } from './me.dto';

@Controller('me')
export class MeController {
  constructor(
    private readonly getMe: GetMeUseCase,
    private readonly updateMe: UpdateMeUseCase,
    private readonly changePassword: ChangePasswordUseCase,
  ) {}

  @Get()
  me(@CurrentActor() actor: Actor): Promise<MeResponseDto> {
    return this.getMe.execute(actor);
  }

  @Patch()
  async update(@CurrentActor() actor: Actor, @Body() body: UpdateMeDto): Promise<MeResponseDto> {
    await this.updateMe.execute(actor, body);
    return this.getMe.execute(actor);
  }

  @Post('password')
  @HttpCode(HttpStatus.NO_CONTENT)
  password(@CurrentActor() actor: Actor, @Body() body: ChangePasswordDto): Promise<void> {
    return this.changePassword.execute(actor, body);
  }
}
