import SwaggerParser from '@apidevtools/swagger-parser';
import type { OpenAPIObject } from '@nestjs/swagger';
import { z } from 'zod';
import { buildOpenApi, buildOpenApiDocument } from './openapi';
import type { ZodComponent } from './openapi/zod-components';

type Json = Record<string, unknown>;
type Operation = {
  operationId?: string;
  security?: Record<string, string[]>[];
  responses: Record<string, { $ref?: string; content?: Record<string, { schema: unknown }> }>;
};

const METHODS = ['get', 'post', 'put', 'patch', 'delete'] as const;
const PUBLIC_PATHS = /^\/api\/v1\/(auth\/|health$)/;
const REF_PREFIX = '#/components/schemas/';

const ROUTES = [
  'DELETE /api/v1/me/devices/{token}',
  'DELETE /api/v1/students/{id}/guardians/{accountId}',
  'GET /api/v1/admin/accounts',
  'GET /api/v1/admin/admins',
  'GET /api/v1/admin/mosques',
  'GET /api/v1/admin/mosques/{id}/students',
  'GET /api/v1/circles/{circleId}/students',
  'GET /api/v1/circles/{id}/sessions',
  'GET /api/v1/circles/{id}/sessions/today',
  'GET /api/v1/circles/{id}/sessions/{date}',
  'GET /api/v1/health',
  'GET /api/v1/me',
  'GET /api/v1/mosques/{id}/attention',
  'GET /api/v1/mosques/{id}/overview',
  'GET /api/v1/mosques/{mosqueId}/circles',
  'GET /api/v1/mosques/{mosqueId}/students',
  'GET /api/v1/recitations/{id}',
  'GET /api/v1/students/{id}',
  'GET /api/v1/students/{id}/attendance',
  'GET /api/v1/students/{id}/paper-history',
  'GET /api/v1/students/{id}/progress',
  'GET /api/v1/students/{id}/recitations',
  'PATCH /api/v1/admin/mosques/{id}',
  'PATCH /api/v1/circles/{id}',
  'PATCH /api/v1/me',
  'PATCH /api/v1/students/{id}',
  'POST /api/v1/admin/accounts/{accountId}/invite',
  'POST /api/v1/admin/admins',
  'POST /api/v1/admin/admins/{accountId}/invite',
  'POST /api/v1/admin/admins/{accountId}/revoke',
  'POST /api/v1/admin/mosques',
  'POST /api/v1/admin/mosques/{id}/deactivate',
  'POST /api/v1/admin/mosques/{id}/manager/invite',
  'POST /api/v1/admin/mosques/{id}/reactivate',
  'POST /api/v1/admin/students/{id}/transfer-codes',
  'POST /api/v1/auth/login',
  'POST /api/v1/auth/logout',
  'POST /api/v1/auth/redeem',
  'POST /api/v1/auth/refresh',
  'POST /api/v1/circles/{circleId}/students',
  'POST /api/v1/circles/{id}/archive',
  'POST /api/v1/circles/{id}/sessions',
  'POST /api/v1/circles/{id}/teacher/invite',
  'POST /api/v1/me/devices',
  'POST /api/v1/me/password',
  'POST /api/v1/mosques/{mosqueId}/circles',
  'POST /api/v1/mosques/{mosqueId}/transfers',
  'POST /api/v1/paper-history/{entryId}/revoke',
  'POST /api/v1/students/{id}/deactivate',
  'POST /api/v1/students/{id}/guardians',
  'POST /api/v1/students/{id}/guardians/{accountId}/invite',
  'POST /api/v1/students/{id}/move',
  'POST /api/v1/students/{id}/paper-history',
  'POST /api/v1/students/{id}/reactivate',
  'POST /api/v1/students/{id}/recitations',
  'POST /api/v1/students/{id}/transfer-codes',
  'PUT /api/v1/admin/mosques/{id}/manager',
  'PUT /api/v1/circles/{id}/sessions/{date}/attendance',
  'PUT /api/v1/circles/{id}/teacher',
  'PUT /api/v1/recitations/{id}',
  'PUT /api/v1/sessions/{id}/attendance',
];

function operations(doc: OpenAPIObject): { route: string; path: string; op: Operation }[] {
  return Object.entries(doc.paths).flatMap(([path, item]) =>
    METHODS.flatMap((method) => {
      const op = (item as Record<string, Operation | undefined>)[method];
      return op ? [{ route: `${method.toUpperCase()} ${path}`, path, op }] : [];
    }),
  );
}

/** Every value in a JSON tree, with its JSON pointer. */
function* nodes(value: unknown, pointer = ''): Generator<[string, Json]> {
  if (Array.isArray(value)) {
    for (const [i, item] of value.entries()) yield* nodes(item, `${pointer}/${i}`);
  } else if (value !== null && typeof value === 'object') {
    yield [pointer, value as Json];
    for (const [key, item] of Object.entries(value)) yield* nodes(item, `${pointer}/${key}`);
  }
}

/**
 * The places in a draft-2020-12 schema (straight from zod) where null is allowed, as paths of
 * steps joined by `/`: a property name, `[]` for array items, `oneOf:2` for a union branch.
 * zod writes "or null" as a `null` type or an `anyOf` with a `null` branch; the other branch of
 * such an `anyOf` continues at the same path, as OpenAPI 3.0 writes it as `nullable: true`.
 */
function nullablePaths(schema: Json, steps: string[] = []): string[] {
  const found: string[] = [];
  const types = schema['type'];
  const keyword = 'anyOf' in schema ? 'anyOf' : 'oneOf';
  const branches = (schema[keyword] ?? []) as Json[];
  const nonNull = branches.filter((branch) => branch['type'] !== 'null');
  if ((Array.isArray(types) && types.includes('null')) || nonNull.length < branches.length) {
    found.push(steps.join('/'));
  }
  if (nonNull.length === 1 && nonNull.length < branches.length) {
    found.push(...nullablePaths(nonNull[0] as Json, steps));
  } else {
    nonNull.forEach((branch, i) =>
      found.push(...nullablePaths(branch, [...steps, `${keyword}:${i}`])),
    );
  }
  for (const [key, property] of Object.entries(
    (schema['properties'] ?? {}) as Record<string, Json>,
  )) {
    found.push(...nullablePaths(property, [...steps, key]));
  }
  if (schema['items'] && typeof schema['items'] === 'object') {
    found.push(...nullablePaths(schema['items'] as Json, [...steps, '[]']));
  }
  return [...new Set(found)];
}

/** The same path for a JSON pointer inside a component of the document. */
function pathOfPointer(parts: string[]): string {
  const steps: string[] = [];
  for (let i = 0; i < parts.length; i++) {
    const part = parts[i] ?? '';
    if (part === 'properties') steps.push(parts[++i] ?? '');
    else if (part === 'items') steps.push('[]');
    else if (part === 'oneOf' || part === 'anyOf') steps.push(`${part}:${parts[++i] ?? ''}`);
    else if (part === 'allOf') i++;
  }
  return steps.join('/');
}

/** The OpenAPI schema at `path`, following `$ref`s and single `allOf`s between the steps. */
function schemaAt(doc: OpenAPIObject, root: Json, path: string): Json | undefined {
  const schemas = (doc.components?.schemas ?? {}) as Record<string, Json>;
  const resolve = (node: Json): Json => {
    const ref = node['$ref'];
    if (typeof ref === 'string') return resolve(schemas[ref.slice(REF_PREFIX.length)] ?? {});
    const allOf = node['allOf'] as Json[] | undefined;
    return allOf?.length === 1 && allOf[0] ? resolve(allOf[0]) : node;
  };
  let node: Json | undefined = root;
  for (const step of path ? path.split('/') : []) {
    if (!node) return undefined;
    const target: Json = resolve(node);
    const branch = /^(oneOf|anyOf):(\d+)$/.exec(step);
    if (step === '[]') node = target['items'] as Json | undefined;
    else if (branch) node = (target[branch[1] ?? ''] as Json[] | undefined)?.[Number(branch[2])];
    else node = (target['properties'] as Record<string, Json> | undefined)?.[step];
  }
  return node;
}

describe('buildOpenApiDocument', () => {
  let doc: OpenAPIObject;
  let components: readonly ZodComponent[];

  beforeAll(async () => {
    // Builds without a database: no DATABASE_URL or app configuration is needed.
    ({ document: doc, components } = await buildOpenApi());
  });

  it('documents exactly the routes of the API', () => {
    expect(
      operations(doc)
        .map((o) => o.route)
        .sort(),
    ).toEqual(ROUTES);
  });

  it('is a valid OpenAPI 3.0 document', async () => {
    expect(doc.openapi).toBe('3.0.0');
    await expect(SwaggerParser.validate(structuredClone(doc) as never)).resolves.toBeDefined();
  });

  it('uses no JSON Schema 2020-12 syntax that OpenAPI 3.0 lacks', () => {
    for (const [pointer, node] of nodes(doc)) {
      const problem = Array.isArray(node['type']) || '$id' in node || '$schema' in node;
      expect({ pointer, problem }).toEqual({ pointer, problem: false });
    }
  });

  it('makes every field the zod contracts allow to be null nullable, and only those', () => {
    let checked = 0;
    for (const component of components) {
      const contract = z.toJSONSchema(component.schema, {
        target: 'draft-2020-12',
        io: component.io,
      }) as Json;
      const documented = doc.components?.schemas?.[component.name] as Json;
      for (const path of nullablePaths(contract).filter(Boolean)) {
        const node = schemaAt(doc, documented, path);
        const field = { component: component.name, path, nullable: node?.['nullable'] };
        expect(field).toEqual({ ...field, nullable: true });
        expect(typeof node?.['type'] === 'string' || node?.['allOf'] !== undefined).toBe(true);
        checked++;
      }
    }
    for (const [pointer, node] of nodes(doc.components?.schemas)) {
      if (node['nullable'] !== true) continue;
      const [, name = '', ...parts] = pointer.split('/');
      const component = components.find((c) => c.name === name);
      const contract = component
        ? nullablePaths(z.toJSONSchema(component.schema, { io: component.io }) as Json)
        : [];
      const path = pathOfPointer(parts);
      expect({ pointer, inContract: contract.includes(path) }).toEqual({
        pointer,
        inContract: true,
      });
    }
    expect(checked).toBeGreaterThan(20);
    expect(schemaAt(doc, doc.components?.schemas?.['CircleDto'] as Json, 'teacherName')).toEqual({
      type: 'string',
      nullable: true,
    });
    expect(schemaAt(doc, doc.components?.schemas?.['MeResponseDto'] as Json, 'fullName')).toEqual({
      type: 'string',
      nullable: true,
    });
  });

  it('names components after their DTOs and references shared ones', () => {
    const names = Object.keys(doc.components?.schemas ?? {});
    expect(names.filter((name) => name.endsWith('_Output'))).toEqual([]);
    const schemas = doc.components?.schemas as Record<string, Json>;
    expect((schemas['MosqueWithInviteDto']?.['properties'] as Json)['invite']).toEqual({
      $ref: `${REF_PREFIX}IssuedInviteDto`,
    });
    expect((schemas['CircleWithInviteDto']?.['properties'] as Json)['circle']).toEqual({
      $ref: `${REF_PREFIX}CircleDto`,
    });
  });

  it('lets response schemas grow: no additionalProperties: false', () => {
    // Request objects are not strict either: the API strips unknown keys (zod z.object).
    for (const [pointer, node] of nodes(doc.components?.schemas)) {
      expect({ pointer, closed: node['additionalProperties'] === false }).toEqual({
        pointer,
        closed: false,
      });
    }
  });

  it('makes the branches of every oneOf mutually exclusive', () => {
    const schemas = (doc.components?.schemas ?? {}) as Record<string, Json>;
    const resolve = (node: Json): Json => {
      const ref = node['$ref'];
      return typeof ref === 'string' ? resolve(schemas[ref.slice(REF_PREFIX.length)] ?? {}) : node;
    };
    const requiredOf = (node: Json) => new Set((node['required'] ?? []) as string[]);
    const constOf = (node: Json, key: string) => {
      const values = ((node['properties'] as Record<string, Json> | undefined)?.[key]?.['enum'] ??
        []) as unknown[];
      return values.length === 1 ? values[0] : undefined;
    };
    /** Both require a property that each fixes to a different single value. */
    const differInAConstant = (a: Json, b: Json) =>
      [...requiredOf(a)].some((key) => {
        const [x, y] = [constOf(a, key), constOf(b, key)];
        return requiredOf(b).has(key) && x !== undefined && y !== undefined && x !== y;
      });
    /** An open schema whose required keys all appear among the other's matches the other too. */
    const contains = (open: Json, other: Json) =>
      open['additionalProperties'] !== false &&
      [...requiredOf(open)].every((key) => requiredOf(other).has(key));

    let unions = 0;
    for (const [pointer, node] of nodes(doc)) {
      const oneOf = node['oneOf'] as Json[] | undefined;
      if (!oneOf) continue;
      unions++;
      const branches = oneOf.map(resolve);
      const discriminator = node['discriminator'] as
        { propertyName: string; mapping?: Record<string, string> } | undefined;
      if (discriminator) {
        // Every branch fixes the discriminator to its own value, and the mapping says so.
        const values = branches.map((b) => constOf(b, discriminator.propertyName));
        expect({ pointer, values: new Set(values).size }).toEqual({
          pointer,
          values: oneOf.length,
        });
        for (const [value, ref] of Object.entries(discriminator.mapping ?? {})) {
          expect({
            pointer,
            value,
            fixed: constOf(resolve({ $ref: ref }), discriminator.propertyName),
          }).toEqual({ pointer, value, fixed: value });
        }
        continue;
      }
      branches.forEach((a, i) =>
        branches.forEach((b, j) => {
          if (i === j) return;
          const exclusive = differInAConstant(a, b) || !contains(a, b);
          expect({ pointer, branches: [i, j], exclusive }).toEqual({
            pointer,
            branches: [i, j],
            exclusive: true,
          });
        }),
      );
    }
    expect(unions).toBeGreaterThanOrEqual(3);
    expect(doc.paths['/api/v1/students/{id}']?.get?.responses['200']).toMatchObject({
      content: {
        'application/json': {
          schema: {
            discriminator: {
              propertyName: 'view',
              mapping: {
                current: `${REF_PREFIX}StudentDetailDto`,
                history: `${REF_PREFIX}StudentHistoryViewDto`,
              },
            },
          },
        },
      },
    });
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

  it('documents the student create replay as its own shape, with no invite fields', () => {
    const create = doc.paths['/api/v1/circles/{circleId}/students']?.post as Operation | undefined;
    const schemas = (doc.components?.schemas ?? {}) as Record<string, Json>;
    const bodyOf = (status: string): Json => {
      const ref = (create?.responses[status]?.content?.['application/json']?.schema ?? {}) as Json;
      return schemas[String(ref['$ref']).slice(REF_PREFIX.length)] ?? {};
    };
    const properties = (schema: Json) => (schema['properties'] ?? {}) as Record<string, Json>;
    const created = bodyOf('201');
    const replayed = bodyOf('200');
    expect(properties(created)['replayed']).toMatchObject({ enum: [false] });
    expect(properties(replayed)['replayed']).toMatchObject({ enum: [true] });
    expect(replayed['required']).toEqual(
      expect.arrayContaining(['replayed', 'student', 'invites']),
    );
    const replayEntry = properties(replayed)['invites']?.['items'] as Json;
    expect(Object.keys(properties(replayEntry))).toEqual(['phone']);
    const createdEntry = properties(created)['invites']?.['items'] as Json;
    expect(Object.keys(properties(createdEntry))).toEqual(['phone', 'invite', 'inviteWithheld']);
  });

  it('documents the shared error body as the default response of every route', () => {
    expect(doc.components?.responses?.['Error']).toEqual({
      description: expect.any(String),
      content: {
        'application/json': { schema: { $ref: `${REF_PREFIX}ErrorResponseDto` } },
      },
    });
    expect(doc.components?.schemas?.['ErrorResponseDto']).toEqual({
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
