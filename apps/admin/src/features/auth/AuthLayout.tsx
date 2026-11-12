import type { ReactNode } from 'react';
import { Navigate, useLocation } from 'react-router';
import { ArchedHeader } from '../../core/design/ArchedHeader';
import { useAuth } from '../../core/session/auth';
import styles from './auth.module.css';

/** The sign-in pages' frame; a signed-in admin is sent on to where they were heading. */
export function AuthLayout({
  title,
  hint,
  children,
}: {
  title: string;
  hint: string;
  children: ReactNode;
}) {
  const { state } = useAuth();
  const location = useLocation();
  if (state.status === 'signedIn') {
    const from = (location.state as { from?: string } | null)?.from;
    return <Navigate to={from ?? '/mosques'} replace />;
  }
  return (
    <div className={styles.page}>
      <ArchedHeader title={title} hint={hint} />
      <main className={styles.body}>{children}</main>
    </div>
  );
}

export function FormError({ message }: { message: string | null }) {
  return message ? (
    <p role="alert" className={styles.formError}>
      {message}
    </p>
  ) : null;
}
