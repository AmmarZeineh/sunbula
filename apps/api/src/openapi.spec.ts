import type { OpenAPIObject } from '@nestjs/swagger';
import { buildOpenApiDocument } from './openapi';

type Operation = {
  operationId?: string;
  security?: Record<string, string[]>[];
  responses: Record<string, { $ref?: string; content?: Record<string, { schema: unknown }> }>;
};

const METHODS = ['get', 'post', 'put', 'patch', 'delete'] as const;
const PUBLIC_PATHS = /^\/api\/v1\/(auth\/|health$)/;

function operations(doc: OpenAPIObject): { route: string; path: string; op: Operation }[] {
  return Object.entries(doc.paths).flatMap(([path, item]) =>
    METHODS.flatMap((method) => {
      const op = (item as Record<string, Operation | undefined>)[method];
      return op ? [{ route: `${method.toUpperCase()} ${path}`, path, op }] : [];
    }),
  );
}

describe('buildOpenApiDocument', () => {
  let doc: OpenAPIObject;

  beforeAll(async () => {
    // Builds without a database: no DATABASE_URL or app configuration is needed.
    doc = await buildOpenApiDocument();
  });

  it('documents every route under /api/v1', () => {
    const routes = operations(doc).map((o) => o.route);
    expect(routes).toHaveLength(49);
    expect(routes).toEqual(
      expect.arrayContaining([
        'POST /api/v1/auth/redeem',
        'POST /api/v1/admin/mosques',
        'POST /api/v1/students/{id}/recitations',
        'GET /api/v1/mosques/{id}/overview',
      ]),
    );
  });

  it('gives every success response with a body a schema', () => {
    for (const { route, op } of operations(doc)) {
      const success = Object.entries(op.responses).filter(([status]) => /^2\d\d$/.test(status));
      expect({ route, success: success.length > 0 }).toEqual({ route, success: true });
      for (const [status, response] of success) {
        const schema = response.content?.['application/json']?.schema;
        const documented = status === '204' ? schema === undefined : schema !== undefined;
        expect({ route, status, documented }).toEqual({ route, status, documented: true });
      }
    }
  });

  it('documents both outcomes of the idempotent recitation submit', () => {
    const submit = doc.paths['/api/v1/students/{id}/recitations']?.post;
    expect(Object.keys(submit?.responses ?? {}).sort()).toEqual(['200', '201', 'default']);
  });

  it('documents the shared error body as the default response of every route', () => {
    expect(doc.components?.responses?.['Error']).toEqual({
      description: expect.any(String),
      content: {
        'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } },
      },
    });
    expect(doc.components?.schemas?.['ErrorResponse']).toMatchObject({
      type: 'object',
      required: ['error'],
      properties: {
        error: {
          type: 'object',
          required: ['code', 'message'],
          properties: { code: { type: 'string' }, message: { type: 'string' } },
        },
      },
    });
    for (const { route, op } of operations(doc)) {
      expect({ route, error: op.responses['default'] }).toEqual({
        route,
        error: { $ref: '#/components/responses/Error' },
      });
    }
  });

  it('requires the bearer token on every route except auth and health', () => {
    expect(doc.components?.securitySchemes?.['bearer']).toEqual({
      type: 'http',
      scheme: 'bearer',
      bearerFormat: 'JWT',
    });
    for (const { route, path, op } of operations(doc)) {
      const expected = PUBLIC_PATHS.test(path) ? undefined : [{ bearer: [] }];
      expect({ route, security: op.security }).toEqual({ route, security: expected });
    }
  });

  it('gives every operation a unique id', () => {
    const ids = operations(doc).map((o) => o.op.operationId);
    expect(ids.every((id) => typeof id === 'string')).toBe(true);
    expect(new Set(ids).size).toBe(ids.length);
  });

  it('is identical when built twice', async () => {
    expect(JSON.stringify(await buildOpenApiDocument())).toBe(JSON.stringify(doc));
  });
});
