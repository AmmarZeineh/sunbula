import {
  mosqueTransfersParamsSchema,
  redeemTransferRequestSchema,
  redeemTransferResponseSchema,
  transferCodeResponseSchema,
} from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class MosqueTransfersParamsDto extends createZodDto(mosqueTransfersParamsSchema) {}
export class RedeemTransferDto extends createZodDto(redeemTransferRequestSchema) {}
export class TransferCodeDto extends createZodDto(transferCodeResponseSchema) {}
export class RedeemTransferResponseDto extends createZodDto(redeemTransferResponseSchema) {}
