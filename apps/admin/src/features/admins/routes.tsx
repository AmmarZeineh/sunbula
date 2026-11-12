import type { RouteObject } from 'react-router';
import { AdminsPage } from './AdminsPage';

export const adminRoutes: RouteObject[] = [{ path: '/admins', element: <AdminsPage /> }];
