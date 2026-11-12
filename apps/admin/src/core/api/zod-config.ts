import { z } from 'zod';

// The Content-Security-Policy forbids eval. Without `jitless`, zod probes `new Function` when the
// first object schema is built (while `contracts` loads) and the browser reports a violation on
// every load. Imported first by main.tsx, before any schema exists.
z.config({ jitless: true });
