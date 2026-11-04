export interface TokenService {
  signAccessToken(accountId: string): Promise<string>;
  verifyAccessToken(token: string): Promise<{ accountId: string }>;
}

export const TOKEN_SERVICE = Symbol('TOKEN_SERVICE');
