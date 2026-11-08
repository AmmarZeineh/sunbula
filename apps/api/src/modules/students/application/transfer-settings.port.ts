export interface TransferSettings {
  /** Pepper for hashing transfer codes (the invite pepper; codes share InviteCode's format). */
  codePepper: string;
}

export const TRANSFER_SETTINGS = Symbol('TRANSFER_SETTINGS');
