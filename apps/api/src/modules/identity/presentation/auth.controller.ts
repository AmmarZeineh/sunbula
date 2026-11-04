import { Body, Controller, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { Public } from '../../../shared/presentation/public.decorator';
import { LoginUseCase } from '../application/login.use-case';
import { LogoutUseCase } from '../application/logout.use-case';
import { RedeemInviteUseCase } from '../application/redeem-invite.use-case';
import { RefreshUseCase } from '../application/refresh.use-case';
import { AuthThrottlerGuard } from './auth-throttler.guard';
import { LoginDto, LogoutDto, RedeemInviteDto, RefreshDto, type TokenPairDto } from './auth.dto';

@Public()
@UseGuards(AuthThrottlerGuard)
@Controller('auth')
export class AuthController {
  constructor(
    private readonly redeemInvite: RedeemInviteUseCase,
    private readonly login: LoginUseCase,
    private readonly refresh: RefreshUseCase,
    private readonly logout: LogoutUseCase,
  ) {}

  @Post('redeem')
  @HttpCode(HttpStatus.OK)
  redeemRoute(@Body() body: RedeemInviteDto): Promise<TokenPairDto> {
    return this.redeemInvite.execute(body);
  }

  @Post('login')
  @HttpCode(HttpStatus.OK)
  loginRoute(@Body() body: LoginDto): Promise<TokenPairDto> {
    return this.login.execute(body);
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  refreshRoute(@Body() body: RefreshDto): Promise<TokenPairDto> {
    return this.refresh.execute(body.refreshToken);
  }

  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  logoutRoute(@Body() body: LogoutDto): Promise<void> {
    return this.logout.execute(body.refreshToken);
  }
}
