import { createHash, randomInt } from 'node:crypto';

const ALPHABET = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
const LENGTH = 8;

export class InviteCode {
  static generate(pepper: string): { plain: string; hash: string } {
    let plain = '';
    for (let i = 0; i < LENGTH; i++) plain += ALPHABET[randomInt(ALPHABET.length)];
    return { plain, hash: InviteCode.hash(plain, pepper) };
  }

  static hash(plain: string, pepper: string): string {
    return createHash('sha256')
      .update(pepper + InviteCode.normalize(plain))
      .digest('hex');
  }

  private static normalize(plain: string): string {
    return plain.toUpperCase().replace(/[\s-]/g, '');
  }
}
