import { isDeepStrictEqual } from 'node:util';
import type { ZodDto } from 'nestjs-zod';
import { z } from 'zod';
import type { DocumentedDtos } from './documented-dtos';

export type SchemaIo = 'input' | 'output';

/** One component schema of the document and the zod schema it is generated from. */
export interface ZodComponent {
  readonly name: string;
  readonly io: SchemaIo;
  readonly schema: z.ZodType;
}

export interface ZodComponents {
  readonly components: readonly ZodComponent[];
  /** OpenAPI 3.0 schemas by component name. */
  readonly schemas: Record<string, object>;
  /** Component name that @nestjs/swagger used → the name in `schemas`. */
  readonly renames: Record<string, string>;
}

/** nestjs-zod names an output DTO `<Dto>_Output`. */
const OUTPUT_SUFFIX = '_Output';
const REF_PREFIX = '#/components/schemas/';

interface NamedDto {
  readonly swaggerName: string;
  readonly io: SchemaIo;
  readonly schema: z.ZodType;
}

function zodSchemaOf(dto: ZodDto): z.ZodType {
  if (!(dto.schema instanceof z.ZodType)) throw new Error(`${dto.name} is not a zod v4 DTO`);
  return dto.schema;
}

function indexByName(dtos: DocumentedDtos): Map<string, NamedDto> {
  const byName = new Map<string, NamedDto>();
  const add = (dto: ZodDto, io: SchemaIo) => {
    const named = { swaggerName: dto.name, io, schema: zodSchemaOf(dto) };
    const existing = byName.get(dto.name);
    if (existing && existing.schema !== named.schema) {
      throw new Error(`Two DTOs named ${dto.name} have different schemas`);
    }
    byName.set(dto.name, named);
  };
  dtos.inputs.forEach((dto) => add(dto, 'input'));
  dtos.outputs.forEach((dto) => add(dto, 'output'));
  return byName;
}

/**
 * A `{ allOf: [{ $ref }] }` with nothing beside it (how zod nests an optional component) becomes
 * the `$ref` itself. `{ allOf: [{ $ref }], nullable: true }` stays: it is how 3.0 says "or null".
 */
function tidy(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(tidy);
  if (value === null || typeof value !== 'object') return value;
  const node = value as Record<string, unknown>;
  const keys = Object.keys(node);
  if (keys.length === 1 && Array.isArray(node['allOf']) && node['allOf'].length === 1) {
    return tidy(node['allOf'][0]);
  }
  return Object.fromEntries(Object.entries(node).map(([key, item]) => [key, tidy(item)]));
}

/** Removes `additionalProperties: false`, so a client accepts fields a newer server adds. */
function openToAdditions(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(openToAdditions);
  if (value === null || typeof value !== 'object') return value;
  return Object.fromEntries(
    Object.entries(value)
      .filter(([key, item]) => !(key === 'additionalProperties' && item === false))
      .map(([key, item]) => [key, openToAdditions(item)]),
  );
}

/**
 * Generates the schemas of one io with zod's own OpenAPI 3.0 target. A schema that is itself a
 * component becomes a `$ref` wherever another component nests it.
 */
function generate(components: readonly ZodComponent[], io: SchemaIo): Record<string, object> {
  const registry = z.registry<{ id: string }>();
  for (const component of components) registry.add(component.schema, { id: component.name });
  const { schemas } = z.toJSONSchema(registry, {
    target: 'openapi-3.0',
    io,
    uri: (id) => `${REF_PREFIX}${id}`,
  });
  return Object.fromEntries(
    Object.entries(schemas).map(([name, schema]) => {
      // `$schema` and `$id` are JSON Schema keywords that OpenAPI 3.0 schema objects lack.
      const rest = Object.entries(schema).filter(([key]) => key !== '$schema' && key !== '$id');
      const plain = tidy(Object.fromEntries(rest)) as object;
      return [name, io === 'output' ? (openToAdditions(plain) as object) : plain];
    }),
  );
}

/**
 * Replaces the component schemas @nestjs/swagger derives from the DTOs (which mangle nullable
 * fields) with schemas generated straight from the zod contracts. Output components drop the
 * `_Output` suffix unless a different input schema already has the name.
 */
export function zodComponents(
  referenced: readonly string[],
  dtos: DocumentedDtos,
  extraOutputs: readonly ZodDto[] = [],
): ZodComponents {
  const byName = indexByName({ inputs: dtos.inputs, outputs: [...dtos.outputs, ...extraOutputs] });
  const wanted = [...new Set([...referenced, ...extraOutputs.map((dto) => dto.name)])];

  const renames: Record<string, string> = {};
  const unique: Record<SchemaIo, NamedDto[]> = { input: [], output: [] };
  const firstOfSchema = new Map<string, NamedDto>();
  for (const swaggerName of wanted) {
    const named = byName.get(swaggerName);
    if (!named) throw new Error(`No zod DTO found for the OpenAPI component ${swaggerName}`);
    // One component per zod schema and io: a second DTO wrapping the same schema aliases it.
    const sameSchema = unique[named.io].find((other) => other.schema === named.schema);
    if (sameSchema) firstOfSchema.set(swaggerName, sameSchema);
    else unique[named.io].push(named);
  }

  const baseName = (named: NamedDto) =>
    named.io === 'output' && named.swaggerName.endsWith(OUTPUT_SUFFIX)
      ? named.swaggerName.slice(0, -OUTPUT_SUFFIX.length)
      : named.swaggerName;

  const inputs = unique.input.map((named) => ({ ...named, name: named.swaggerName }));
  const inputSchemas = generate(inputs, 'input');
  const keepSuffix = new Set<string>();
  let outputs: (NamedDto & { name: string })[] = [];
  let outputSchemas: Record<string, object> = {};
  for (;;) {
    outputs = unique.output.map((named) => ({
      ...named,
      name: keepSuffix.has(named.swaggerName) ? named.swaggerName : baseName(named),
    }));
    outputSchemas = generate(outputs, 'output');
    const clashing = outputs.filter(
      (output) =>
        !keepSuffix.has(output.swaggerName) &&
        output.name in inputSchemas &&
        !isDeepStrictEqual(inputSchemas[output.name], outputSchemas[output.name]),
    );
    if (clashing.length === 0) break;
    clashing.forEach((output) => keepSuffix.add(output.swaggerName));
  }

  const components = [...inputs, ...outputs];
  for (const component of components) renames[component.swaggerName] = component.name;
  for (const [alias, named] of firstOfSchema) renames[alias] = renames[named.swaggerName] ?? '';
  return {
    components: components.map(({ name, io, schema }) => ({ name, io, schema })),
    schemas: { ...inputSchemas, ...outputSchemas },
    renames,
  };
}

/** Points every `$ref`, and every discriminator mapping, to a renamed component's new name. */
export function renameRefs<T>(value: T, renames: Record<string, string>): T {
  const renamed = (ref: string) => {
    if (!ref.startsWith(REF_PREFIX)) return ref;
    const name = ref.slice(REF_PREFIX.length);
    return `${REF_PREFIX}${renames[name] ?? name}`;
  };
  const visit = (node: unknown): unknown => {
    if (Array.isArray(node)) return node.map(visit);
    if (node === null || typeof node !== 'object') return node;
    return Object.fromEntries(
      Object.entries(node).map(([key, item]) => {
        if (key === '$ref' && typeof item === 'string') return [key, renamed(item)];
        if (key === 'mapping' && item !== null && typeof item === 'object') {
          return [
            key,
            Object.fromEntries(
              Object.entries(item).map(([value, ref]) => [
                value,
                typeof ref === 'string' ? renamed(ref) : visit(ref),
              ]),
            ),
          ];
        }
        return [key, visit(item)];
      }),
    );
  };
  return visit(value) as T;
}
