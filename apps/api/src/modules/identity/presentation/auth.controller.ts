import { Body, Controller, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { Public } from '../../../shared/presentation/public.decorator';
import { LoginUseCase } from '../application/login.use-case';
import { LogoutUseCase } from '../application/logout.use-case';
import { RedeemInviteUseCase } from '../application/redeem-invite.use-case';
import { RefreshUseCase } from '../application/refresh.use-case';
import { AuthThrottlerGuard } from './auth-throttler.guard';
import { LoginDto, LogoutDto, RedeemInviteDto, RefreshDto, TokenPairDto } from './auth.dto';

@Public()
@UseGuards(AuthThrottlerGuard)
@ApiTags('auth')
@Controller('auth')
export class AuthController {
  constructor(
    private readonly redeemInvite: RedeemInviteUseCase,
    private readonly login: LoginUseCase,
    private readonly refresh: RefreshUseCase,
    private readonly logout: LogoutUseCase,
  ) {}

  @Post('redeem')
  @ApiResponseBody(HttpStatus.OK, TokenPairDto)
  @HttpCode(HttpStatus.OK)
  redeemRoute(@Body() body: RedeemInviteDto): Promise<TokenPairDto> {
    return this.redeemInvite.execute(body);
  }

  @Post('login')
  @ApiResponseBody(HttpStatus.OK, TokenPairDto)
  @HttpCode(HttpStatus.OK)
  loginRoute(@Body() body: LoginDto): Promise<TokenPairDto> {
    return this.login.execute(body);
  }

  @Post('refresh')
  @ApiResponseBody(HttpStatus.OK, TokenPairDto)
  @HttpCode(HttpStatus.OK)
  refreshRoute(@Body() body: RefreshDto): Promise<TokenPairDto> {
    return this.refresh.execute(body.refreshToken);
  }

  @Post('logout')
  @ApiNoContentResponse()
  @HttpCode(HttpStatus.NO_CONTENT)
  logoutRoute(@Body() body: LogoutDto): Promise<void> {
    return this.logout.execute(body.refreshToken);
  }
}
