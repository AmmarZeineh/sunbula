import 'reflect-metadata';
import { writeFileSync } from 'node:fs';
import path from 'node:path';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, type OpenAPIObject, SwaggerModule } from '@nestjs/swagger';
import { cleanupOpenApiDoc } from 'nestjs-zod';
import { AppModule } from './app.module';
import { configureApp } from './configure-app';
import { ErrorResponseDto } from './shared/presentation/api-docs';

const OUTPUT = path.resolve(__dirname, '..', '..', 'openapi.json');
const METHODS = ['get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace'] as const;

/** Maps whose entry order carries meaning (route order, a schema's property order). */
const ORDERED_MAPS = new Set(['paths', 'properties']);

/**
 * The same document with every other object's keys sorted. Schema generation does not emit
 * keywords in a stable order (it differs even between two builds in one process), so the
 * committed file would change on every run without this.
 */
function canonical(value: unknown, keepOrder = false): unknown {
  if (Array.isArray(value)) return value.map((item) => canonical(item));
  if (value === null || typeof value !== 'object') return value;
  const entries = Object.entries(value);
  if (!keepOrder) entries.sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
  return Object.fromEntries(
    // An entry of an ordered map is a route or a property schema, whatever its name.
    entries.map(([key, item]) => [key, canonical(item, !keepOrder && ORDERED_MAPS.has(key))]),
  );
}

/** Every route answers errors with the shared `{ error: { code, message } }` body. */
function withSharedErrorResponse(doc: OpenAPIObject): OpenAPIObject {
  const errorSchema = Object.keys(doc.components?.schemas ?? {}).find((name) =>
    name.startsWith(ErrorResponseDto.name),
  );
  if (!errorSchema) throw new Error('ErrorResponseDto is missing from the OpenAPI components');
  const { [errorSchema]: schema, ...schemas } = doc.components?.schemas ?? {};
  const components = {
    ...doc.components,
    schemas: { ...schemas, ErrorResponse: schema as object },
    responses: {
      ...doc.components?.responses,
      Error: {
        description: 'Any error: a stable `code` (SCREAMING_SNAKE) and an English `message`.',
        content: { 'application/json': { schema: { $ref: '#/components/schemas/ErrorResponse' } } },
      },
    },
  };
  for (const item of Object.values(doc.paths)) {
    for (const method of METHODS) {
      const operation = item[method];
      if (operation) operation.responses['default'] = { $ref: '#/components/responses/Error' };
    }
  }
  return { ...doc, components };
}

/**
 * The OpenAPI document of the HTTP API, built from the controllers and their zod DTOs. The app
 * runs in preview mode: no provider is instantiated, so no database or configuration is needed.
 */
export async function buildOpenApiDocument(): Promise<OpenAPIObject> {
  const app = await NestFactory.create(AppModule, { preview: true, logger: ['error'] });
  try {
    configureApp(app);
    const config = new DocumentBuilder()
      .setTitle('Sunbula API')
      .setDescription('Quran memorization circles: mosques, circles, students and recitations.')
      .setVersion('1')
      .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'bearer')
      .build();
    const doc = SwaggerModule.createDocument(app, config, { extraModels: [ErrorResponseDto] });
    return canonical(withSharedErrorResponse(cleanupOpenApiDoc(doc))) as OpenAPIObject;
  } finally {
    await app.close();
  }
}

async function main(): Promise<void> {
  const doc = await buildOpenApiDocument();
  writeFileSync(OUTPUT, `${JSON.stringify(doc, null, 2)}\n`);
  process.stdout.write(`Wrote ${OUTPUT}\n`);
}

if (require.main === module) {
  main().catch((error: unknown) => {
    process.stderr.write(`${error instanceof Error ? error.message : String(error)}\n`);
    process.exitCode = 1;
  });
}
