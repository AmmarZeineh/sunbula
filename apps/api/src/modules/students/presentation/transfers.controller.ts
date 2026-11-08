import { Body, Controller, HttpStatus, Param, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Actor } from '../../../shared/application/actor';
import { ApiResponseBody } from '../../../shared/presentation/api-docs';
import { CurrentActor } from '../../../shared/presentation/current-actor.decorator';
import { CreateTransferCodeUseCase } from '../application/create-transfer-code.use-case';
import { RedeemTransferUseCase } from '../application/redeem-transfer.use-case';
import { presentStudent } from './student.presenter';
import { StudentIdParamsDto } from './students.dto';
import { TransferThrottlerGuard } from './transfer-throttler.guard';
import {
  MosqueTransfersParamsDto,
  RedeemTransferDto,
  RedeemTransferResponseDto,
  TransferCodeDto,
} from './transfers.dto';

/** Moving a student between mosques. Every use case asserts its own access rule. */
@ApiTags('transfers')
@ApiBearerAuth('bearer')
@Controller()
export class TransfersController {
  constructor(
    private readonly createTransferCode: CreateTransferCodeUseCase,
    private readonly redeemTransfer: RedeemTransferUseCase,
  ) {}

  @Post('students/:id/transfer-codes')
  @ApiResponseBody(HttpStatus.CREATED, TransferCodeDto)
  async createCode(
    @CurrentActor() actor: Actor,
    @Param() params: StudentIdParamsDto,
  ): Promise<TransferCodeDto> {
    const created = await this.createTransferCode.execute(actor, params.id);
    return { code: created.code, expiresAt: created.expiresAt.toISOString() };
  }

  @Post('mosques/:mosqueId/transfers')
  @ApiResponseBody(HttpStatus.CREATED, RedeemTransferResponseDto)
  @UseGuards(TransferThrottlerGuard)
  async redeem(
    @CurrentActor() actor: Actor,
    @Param() params: MosqueTransfersParamsDto,
    @Body() body: RedeemTransferDto,
  ): Promise<RedeemTransferResponseDto> {
    const student = await this.redeemTransfer.execute(actor, params.mosqueId, body);
    return { student: presentStudent(student) };
  }
}
