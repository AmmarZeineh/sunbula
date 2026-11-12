import { useMemo } from 'react';
import { Navigate, Outlet, useRoutes, type RouteObject } from 'react-router';
import { AuthProvider, RequireAdmin } from '../core/session/auth';
import type { Session } from '../core/session/session';
import { RedeemPage } from '../features/auth/RedeemPage';
import { SignInPage } from '../features/auth/SignInPage';

/** Each feature's pages, all behind RequireAdmin (Tasks 6–8 add theirs). */
const featureRoutes: RouteObject[] = [];

/**
 * The dashboard's pages. Declarative routing: the dashboard has no loaders or actions, and the
 * data router's Request objects do not run under jsdom on Node 26 (ledger ruling, Task 5).
 */
export function appRoutes(session: Session, extra: RouteObject[] = []): RouteObject[] {
  return [
    {
      element: (
        <AuthProvider session={session}>
          <Outlet />
        </AuthProvider>
      ),
      children: [
        { path: '/sign-in', element: <SignInPage /> },
        { path: '/redeem', element: <RedeemPage /> },
        {
          element: <RequireAdmin />,
          children: [
            { path: '/', element: <Navigate to="/mosques" replace /> },
            ...featureRoutes,
            ...extra,
          ],
        },
        { path: '*', element: <Navigate to="/" replace /> },
      ],
    },
  ];
}

export function AppRoutes({ session, extra }: { session: Session; extra?: RouteObject[] }) {
  const routes = useMemo(() => appRoutes(session, extra), [session, extra]);
  return useRoutes(routes);
}
