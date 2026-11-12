import type { RouteObject } from 'react-router';
import { MosquePage } from './MosquePage';
import { MosquesPage } from './MosquesPage';

export const mosqueRoutes: RouteObject[] = [
  { path: '/mosques', element: <MosquesPage /> },
  { path: '/mosques/:id', element: <MosquePage /> },
];
