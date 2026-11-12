import { useState } from 'react';
import { Link } from 'react-router';
import { Button } from '../../core/design/Button';
import { Field } from '../../core/design/Field';
import { normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { redeemInvite } from './api';
import styles from './auth.module.css';
import { AuthLayout, FormError } from './AuthLayout';
import { useAuthForm } from './useAuthForm';

/** The API's rule (PASSWORD_TOO_SHORT); checked here so a short one is not sent. */
const MIN_PASSWORD = 8;

/** First sign-in of an invited admin: phone, the code from WhatsApp, and a new password. */
export function RedeemPage() {
  const [phone, setPhone] = useState('');
  const [code, setCode] = useState('');
  const [password, setPassword] = useState('');
  const form = useAuthForm(
    () =>
      redeemInvite({
        phone: normalizePhone(phone),
        code: normalizePhone(code).toUpperCase(),
        password,
      }),
    () => ({
      phone: normalizePhone(phone) ? undefined : ar.errors.INVALID_PHONE,
      code: normalizePhone(code) ? undefined : ar.errors.INVITE_CODE_MISMATCH,
      password: password.length >= MIN_PASSWORD ? undefined : ar.errors.PASSWORD_TOO_SHORT,
    }),
  );

  return (
    <AuthLayout title={ar.auth.redeemTitle} hint={ar.auth.redeemHint}>
      <form
        className={styles.form}
        noValidate
        onSubmit={(event) => {
          event.preventDefault();
          void form.submit();
        }}
      >
        <Field
          label={ar.auth.phone}
          type="tel"
          dir="ltr"
          autoComplete="username"
          inputMode="tel"
          value={phone}
          onChange={(e) => setPhone(e.target.value)}
          error={form.fieldErrors.phone}
          required
        />
        <Field
          label={ar.auth.code}
          dir="ltr"
          autoComplete="one-time-code"
          autoCapitalize="characters"
          spellCheck={false}
          value={code}
          onChange={(e) => setCode(e.target.value)}
          error={form.fieldErrors.code}
          required
        />
        <Field
          label={ar.auth.newPassword}
          type="password"
          autoComplete="new-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          error={form.fieldErrors.password}
          required
        />
        <FormError message={form.formError} />
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.auth.continue}
        </Button>
      </form>
      <Link to="/sign-in" className={styles.switch}>
        {ar.auth.backToSignIn}
      </Link>
    </AuthLayout>
  );
}
