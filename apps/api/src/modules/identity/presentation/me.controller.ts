import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { ChangePasswordUseCase } from '../application/change-password.use-case';
import { GetMeUseCase } from '../application/get-me.use-case';
import { UpdateMeUseCase } from '../application/update-me.use-case';
import { ChangePasswordDto, MeResponseDto, UpdateMeDto } from './me.dto';
import { PasswordChangeThrottlerGuard } from './password-change-throttler.guard';

@ApiTags('me')
@ApiBearerAuth('bearer')
@Controller('me')
export class MeController {
  constructor(
    private readonly getMe: GetMeUseCase,
    private readonly updateMe: UpdateMeUseCase,
    private readonly changePassword: ChangePasswordUseCase,
  ) {}

  @Get()
  @ApiResponseBody(HttpStatus.OK, MeResponseDto)
  me(@CurrentActor() actor: Actor): Promise<MeResponseDto> {
    return this.getMe.execute(actor);
  }

  @Patch()
  @ApiResponseBody(HttpStatus.OK, MeResponseDto)
  async update(@CurrentActor() actor: Actor, @Body() body: UpdateMeDto): Promise<MeResponseDto> {
    await this.updateMe.execute(actor, body);
    return this.getMe.execute(actor);
  }

  @Post('password')
  @UseGuards(PasswordChangeThrottlerGuard)
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  password(@CurrentActor() actor: Actor, @Body() body: ChangePasswordDto): Promise<void> {
    return this.changePassword.execute(actor, body);
  }
}
