import type { TokenPairResponse } from 'contracts';
import { useState } from 'react';
import { ApiError, errorMessage } from '../../core/api/errors';
import { useAuth } from '../../core/session/auth';

export type FieldName = 'phone' | 'code' | 'password';

/** Errors that belong under one field; anything else shows under the form. */
const fieldOf: Record<string, FieldName> = {
  INVALID_PHONE: 'phone',
  PASSWORD_TOO_SHORT: 'password',
  INVALID_INVITE: 'code',
  INVITE_CODE_MISMATCH: 'code',
  INVITE_EXPIRED: 'code',
  INVITE_LOCKED: 'code',
  INVITE_REVOKED: 'code',
  INVITE_USED: 'code',
};

/**
 * Submits a sign-in form and admits the account. The page itself leaves for the dashboard once
 * the session is signed in, so a refused (non-admin) account simply stays here with the notice.
 */
export function useAuthForm(
  call: () => Promise<TokenPairResponse>,
  validate: () => Partial<Record<FieldName, string | undefined>>,
) {
  const auth = useAuth();
  const [busy, setBusy] = useState(false);
  const [fieldErrors, setFieldErrors] = useState<Partial<Record<FieldName, string>>>({});
  const [formError, setFormError] = useState<string | null>(null);

  async function submit() {
    if (busy) return;
    setFormError(null);
    const invalid = validate();
    const messages = Object.fromEntries(Object.entries(invalid).filter(([, m]) => m));
    setFieldErrors(messages);
    if (Object.keys(messages).length > 0) return;
    setBusy(true);
    try {
      await auth.establish(await call());
    } catch (error) {
      const field = error instanceof ApiError ? fieldOf[error.code] : undefined;
      if (field) setFieldErrors({ [field]: errorMessage(error) });
      else setFormError(errorMessage(error));
    } finally {
      setBusy(false);
    }
  }

  const notice = auth.state.status === 'signedOut' ? auth.state.notice : null;
  return { busy, fieldErrors, formError: formError ?? notice, submit };
}
