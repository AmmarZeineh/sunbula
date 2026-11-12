import { meResponseSchema, type MeResponse, type TokenPairResponse } from 'contracts';
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { Navigate, Outlet, useLocation } from 'react-router';
import { api } from '../api/client';
import { ApiError } from '../api/errors';
import { FailureView } from '../design/FailureView';
import { Shimmer } from '../design/Shimmer';
import { ar } from '../i18n/ar';
import type { Session, SignOutReason } from './session';

type AuthState =
  | { status: 'checking' }
  | { status: 'offline' }
  | { status: 'signedOut'; notice: string | null }
  | { status: 'signedIn'; me: MeResponse };

export interface Auth {
  state: AuthState;
  /** After login or redeem: keeps the tokens only if the account is a platform admin. */
  establish(pair: TokenPairResponse): Promise<void>;
  signOut(): void;
  /** Tries again to restore the tab's session after a reload found no connection. */
  retry(): void;
}

const AuthContext = createContext<Auth | null>(null);

const notices: Record<SignOutReason, string | null> = {
  expired: ar.errors.SESSION_EXPIRED,
  idle: ar.auth.idleNotice,
  not_admin: ar.auth.notAdmin,
  user: null,
};

const isAdmin = (me: MeResponse) => me.roles.some((role) => role.role === 'ADMIN');

async function fetchMe(): Promise<MeResponse> {
  return api('/me', { schema: meResponseSchema });
}

/**
 * Who is signed in. On start it restores the tab's session (a reload); every sign-out, whatever
 * its cause (button, idle, expired, not an admin), lands back on the sign-in page with a notice.
 */
export function AuthProvider({ session, children }: { session: Session; children: ReactNode }) {
  const [state, setState] = useState<AuthState>(() =>
    session.hasStoredSession() ? { status: 'checking' } : { status: 'signedOut', notice: null },
  );

  useEffect(
    () => session.subscribe((reason) => setState({ status: 'signedOut', notice: notices[reason] })),
    [session],
  );

  const admit = useCallback(async () => {
    const me = await fetchMe();
    if (!isAdmin(me)) {
      session.signOut('not_admin');
      return;
    }
    setState({ status: 'signedIn', me });
  }, [session]);

  // A reload restores the tab's session. Offline keeps the stored token and offers a retry;
  // only a refused token ends the session.
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    if (!session.hasStoredSession()) return;
    let live = true;
    const offline = () => live && setState({ status: 'offline' });
    void (async () => {
      const outcome = await session.restore();
      if (outcome === 'offline') return offline();
      if (outcome === 'refused') {
        if (live) session.signOut('expired');
        return;
      }
      await admit().catch((error: unknown) => {
        if (!live || !(error instanceof ApiError)) return;
        if (error.code === 'OFFLINE') offline();
        else if (error.code !== 'SESSION_EXPIRED') session.signOut('user');
      });
    })();
    return () => {
      live = false;
    };
  }, [session, admit, attempt]);

  const retry = useCallback(() => {
    setState({ status: 'checking' });
    setAttempt((n) => n + 1);
  }, []);

  const establish = useCallback(
    async (pair: TokenPairResponse) => {
      session.signIn(pair);
      try {
        await admit();
      } catch (error) {
        session.signOut('user');
        throw error;
      }
    },
    [session, admit],
  );

  const auth = useMemo<Auth>(
    () => ({ state, establish, retry, signOut: () => session.signOut('user') }),
    [state, establish, retry, session],
  );
  return <AuthContext.Provider value={auth}>{children}</AuthContext.Provider>;
}

export function useAuth(): Auth {
  const auth = useContext(AuthContext);
  if (!auth) throw new Error('useAuth outside AuthProvider');
  return auth;
}

/** The signed-in admin; only inside RequireAdmin. */
export function useMe(): MeResponse {
  const { state } = useAuth();
  if (state.status !== 'signedIn') throw new Error('useMe outside RequireAdmin');
  return state.me;
}

/** Pages behind it need a signed-in platform admin; anyone else goes to sign-in. */
export function RequireAdmin() {
  const { state, retry } = useAuth();
  const location = useLocation();
  if (state.status === 'checking') return <Shimmer rows={4} label={ar.auth.checking} />;
  if (state.status === 'offline') {
    return <FailureView message={ar.errors.OFFLINE} onRetry={retry} />;
  }
  if (state.status === 'signedOut') {
    return <Navigate to="/sign-in" replace state={{ from: location.pathname + location.search }} />;
  }
  return <Outlet />;
}
