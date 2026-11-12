import { createBrowserRouter, type RouteObject } from 'react-router';

/** The dashboard's pages; each feature adds its routes (Tasks 5–8). */
export const routes: RouteObject[] = [{ path: '*', element: null }];

export function createRouter() {
  return createBrowserRouter(routes);
}
