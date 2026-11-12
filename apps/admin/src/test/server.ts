import { setupServer } from 'msw/node';

/** The fake API every test talks to; each test adds the handlers it needs. */
export const server = setupServer();

/** The API's origin as jsdom sees it: relative /api/v1 URLs resolve against it. */
export const API = 'http://localhost:3000/api/v1';
