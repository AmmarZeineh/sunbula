import type { ReactNode } from 'react';
import { useLocation, useNavigate } from 'react-router';
import { ArchedHeader } from '../design/ArchedHeader';
import { ar } from '../i18n/ar';
import { useAuth } from '../session/auth';
import styles from './layout.module.css';

const sections = [
  { path: '/mosques', label: ar.nav.mosques },
  { path: '/accounts', label: ar.nav.accounts },
  { path: '/admins', label: ar.nav.admins },
] as const;

function SignOut() {
  const { signOut } = useAuth();
  return (
    <button type="button" className={styles.signOut} onClick={signOut}>
      {ar.auth.signOut}
    </button>
  );
}

/** A main page's header: the section tabs and sign-out. */
export function MainHeader({ title, hint }: { title: string; hint?: ReactNode }) {
  const navigate = useNavigate();
  const { pathname } = useLocation();
  return (
    <ArchedHeader
      title={title}
      hint={hint}
      end={<SignOut />}
      tabs={sections.map((s) => ({
        label: s.label,
        active: pathname.startsWith(s.path),
        onSelect: () => void navigate(s.path),
      }))}
    />
  );
}

/** An inner page's header: back to its section, and sign-out. */
export function DetailHeader({
  title,
  hint,
  backTo,
}: {
  title: string;
  hint?: ReactNode;
  backTo: string;
}) {
  const navigate = useNavigate();
  return (
    <ArchedHeader
      title={title}
      hint={hint}
      end={<SignOut />}
      onBack={() => void navigate(backTo)}
      backLabel={ar.nav.back}
    />
  );
}

/** The page body under the header, at the width the mockups use. */
export function PageBody({ children }: { children: ReactNode }) {
  return <main className={styles.body}>{children}</main>;
}
