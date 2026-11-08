import 'reflect-metadata';
import { writeFileSync } from 'node:fs';
import path from 'node:path';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, type OpenAPIObject, SwaggerModule } from '@nestjs/swagger';
import { cleanupOpenApiDoc } from 'nestjs-zod';
import { AppModule } from './app.module';
import { configureApp } from './configure-app';
import { canonical } from './openapi/canonical';
import { documentedDtos } from './openapi/documented-dtos';
import { renameRefs, type ZodComponent, zodComponents } from './openapi/zod-components';
import { ErrorResponseDto } from './shared/presentation/api-docs';

const OUTPUT = path.resolve(__dirname, '..', '..', 'openapi.json');
const METHODS = ['get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace'] as const;

export interface OpenApiBuild {
  readonly document: OpenAPIObject;
  /** The component schemas of the document with the zod schemas they come from. */
  readonly components: readonly ZodComponent[];
}

/** Every route answers errors with the shared `{ error: { code, message } }` body. */
function withSharedErrorResponse(doc: OpenAPIObject, errorSchema: string): OpenAPIObject {
  for (const item of Object.values(doc.paths)) {
    for (const method of METHODS) {
      const operation = item[method];
      if (operation) operation.responses['default'] = { $ref: '#/components/responses/Error' };
    }
  }
  return {
    ...doc,
    components: {
      ...doc.components,
      responses: {
        ...doc.components?.responses,
        Error: {
          description: 'Any error: a stable `code` (SCREAMING_SNAKE) and an English `message`.',
          content: {
            'application/json': { schema: { $ref: `#/components/schemas/${errorSchema}` } },
          },
        },
      },
    },
  };
}

/**
 * The OpenAPI 3.0 document of the HTTP API. @nestjs/swagger contributes the routes, parameters
 * and security; the component schemas are generated from the zod contracts (see
 * zod-components.ts). The app runs in preview mode: no provider is instantiated, so no database
 * or configuration is needed.
 */
export async function buildOpenApi(): Promise<OpenApiBuild> {
  const app = await NestFactory.create(AppModule, { preview: true, logger: ['error'] });
  try {
    configureApp(app);
    const config = new DocumentBuilder()
      .setTitle('Sunbula API')
      .setDescription('Quran memorization circles: mosques, circles, students and recitations.')
      .setVersion('1')
      .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'bearer')
      .build();
    const swaggerDoc = cleanupOpenApiDoc(SwaggerModule.createDocument(app, config));
    const { components, schemas, renames } = zodComponents(
      Object.keys(swaggerDoc.components?.schemas ?? {}),
      documentedDtos(app),
      [ErrorResponseDto],
    );
    const doc = withSharedErrorResponse(
      {
        ...swaggerDoc,
        paths: renameRefs(swaggerDoc.paths, renames),
        components: { ...swaggerDoc.components, schemas },
      },
      renames[ErrorResponseDto.name] ?? ErrorResponseDto.name,
    );
    return { document: canonical(doc) as OpenAPIObject, components };
  } finally {
    await app.close();
  }
}

export async function buildOpenApiDocument(): Promise<OpenAPIObject> {
  return (await buildOpenApi()).document;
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
