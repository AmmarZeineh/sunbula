import { Body, Controller, Get, HttpCode, HttpStatus, Post } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ChangePasswordUseCase } from '../application/change-password.use-case';
import { GetMeUseCase } from '../application/get-me.use-case';
import { ChangePasswordDto, type MeResponseDto } from './me.dto';

@Controller('me')
export class MeController {
  constructor(
    private readonly getMe: GetMeUseCase,
    private readonly changePassword: ChangePasswordUseCase,
  ) {}

  @Get()
  me(@CurrentActor() actor: Actor): Promise<MeResponseDto> {
    return this.getMe.execute(actor);
  }

  @Post('password')
  @HttpCode(HttpStatus.NO_CONTENT)
  password(@CurrentActor() actor: Actor, @Body() body: ChangePasswordDto): Promise<void> {
    return this.changePassword.execute(actor, body);
  }
}
