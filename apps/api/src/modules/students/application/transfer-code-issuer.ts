import { Inject, Injectable } from '@nestjs/common';
import { CLOCK, type Clock } from '../../../shared/domain/clock';
import { InviteCode } from '../../identity';
import { TransferCode } from '../domain/transfer-code';
import {
  TRANSFER_CODE_REPOSITORY,
  type TransferCodeRepository,
} from './transfer-code.repository.port';
import { TRANSFER_SETTINGS, type TransferSettings } from './transfer-settings.port';

export interface CreatedTransferCode {
  code: string;
  expiresAt: Date;
}

/**
 * Issues a student's transfer code once the caller has authorized the release: a fresh 7-day,
 * single-use code; the student's older open codes stop working. Only its hash is stored. The
 * caller holds the student's lock (every write to a student's codes does, see
 * RedeemTransferUseCase) inside its transaction.
 */
@Injectable()
export class TransferCodeIssuer {
  constructor(
    @Inject(TRANSFER_CODE_REPOSITORY) private readonly transferCodes: TransferCodeRepository,
    @Inject(TRANSFER_SETTINGS) private readonly settings: TransferSettings,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async issue(studentId: string, issuedBy: string): Promise<CreatedTransferCode> {
    await this.transferCodes.revokeOpenForStudent(studentId, issuedBy, this.clock.now());
    const { plain, hash } = InviteCode.generate(this.settings.codePepper);
    const transferCode = TransferCode.issue(
      { studentId, codeHash: hash, createdBy: issuedBy },
      this.clock,
    );
    await this.transferCodes.save(transferCode);
    return { code: plain, expiresAt: transferCode.expiresAt };
  }
}
