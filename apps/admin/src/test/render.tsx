import { render } from '@testing-library/react';
import { MemoryRouter, useLocation, type RouteObject } from 'react-router';
import { App, createQueryClient } from '../app/App';
import { AppRoutes } from '../app/router';
import { startSession } from '../core/session/session';

/** Where the app is now, kept current as it navigates. */
export interface CurrentLocation {
  pathname: string;
}

function LocationProbe({ into }: { into: CurrentLocation }) {
  into.pathname = useLocation().pathname;
  return null;
}

/** The whole app at `path`, against the fake API, with a fresh session and cache. */
export function renderApp(path: string, options: { extraRoutes?: RouteObject[] } = {}) {
  const session = startSession();
  const location: CurrentLocation = { pathname: path };
  const view = render(
    <App queryClient={createQueryClient()}>
      <MemoryRouter initialEntries={[path]}>
        <LocationProbe into={location} />
        <AppRoutes session={session} extra={options.extraRoutes} />
      </MemoryRouter>
    </App>,
  );
  return { ...view, location, session };
}
