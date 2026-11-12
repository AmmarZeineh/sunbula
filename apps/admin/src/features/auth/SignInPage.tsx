import { useState } from 'react';
import { Link } from 'react-router';
import { Button } from '../../core/design/Button';
import { Field } from '../../core/design/Field';
import { normalizePhone } from '../../core/format/phone';
import { ar } from '../../core/i18n/ar';
import { login } from './api';
import styles from './auth.module.css';
import { AuthLayout, FormError } from './AuthLayout';
import { useAuthForm } from './useAuthForm';

export function SignInPage() {
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState('');
  const form = useAuthForm(
    () => login({ phone: normalizePhone(phone), password }),
    () => ({
      phone: normalizePhone(phone) ? undefined : ar.errors.INVALID_PHONE,
      password: password ? undefined : ar.auth.passwordMissing,
    }),
  );

  return (
    <AuthLayout title={ar.auth.signInTitle} hint={ar.auth.signInHint}>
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
          label={ar.auth.password}
          type="password"
          autoComplete="current-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          error={form.fieldErrors.password}
          required
        />
        <FormError message={form.formError} />
        <Button type="submit" tone="night" wide busy={form.busy}>
          {ar.auth.signIn}
        </Button>
      </form>
      <Link to="/redeem" className={styles.switch}>
        {ar.auth.haveCode}
      </Link>
    </AuthLayout>
  );
}
