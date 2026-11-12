// Must stay first: configures zod before any schema is built.
import './core/api/zod-config';
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router';
import { App, createQueryClient } from './app/App';
import { AppRoutes } from './app/router';
import './core/design/tokens.css';
import { startSession } from './core/session/session';

const root = document.getElementById('root');
if (!root) throw new Error('index.html has no #root');
const session = startSession();
createRoot(root).render(
  <StrictMode>
    <App queryClient={createQueryClient()}>
      <BrowserRouter>
        <AppRoutes session={session} />
      </BrowserRouter>
    </App>
  </StrictMode>,
);
