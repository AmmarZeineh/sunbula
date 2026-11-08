import { applyDecorators } from '@nestjs/common';
import { ApiExtraModels, ApiResponse, getSchemaPath } from '@nestjs/swagger';
import { errorResponseSchema } from 'contracts';
import { createZodDto, type ZodDto } from 'nestjs-zod';

/** The body of every error response, documented once as a shared component. */
export class ErrorResponseDto extends createZodDto(errorResponseSchema) {}

const RESPONSE_DTOS = Symbol('responseDtos');

/** Records the response DTOs of a handler, so the OpenAPI build can find their zod schemas. */
function recordResponseDtos(dtos: ZodDto[]): MethodDecorator {
  return (_target, _key, descriptor) => {
    const handler = descriptor.value as object;
    const recorded = (Reflect.getMetadata(RESPONSE_DTOS, handler) as ZodDto[] | undefined) ?? [];
    Reflect.defineMetadata(RESPONSE_DTOS, [...recorded, ...dtos], handler);
  };
}

/** The response DTOs documented on a handler with `ApiResponseBody`/`ApiOneOfResponse`. */
export function documentedResponseDtos(handler: object): readonly ZodDto[] {
  return (Reflect.getMetadata(RESPONSE_DTOS, handler) as ZodDto[] | undefined) ?? [];
}

/**
 * Documents a response body: the DTO's output schema, or an array of them for `[Dto]`. Docs only;
 * it changes neither the status code nor how the body is serialized.
 */
export function ApiResponseBody(
  status: number,
  dto: ZodDto | [ZodDto],
  description?: string,
): MethodDecorator {
  const item = Array.isArray(dto) ? dto[0] : dto;
  return applyDecorators(
    ApiResponse({
      status,
      ...(description !== undefined && { description }),
      type: Array.isArray(dto) ? [item.Output] : item.Output,
    }),
    recordResponseDtos([item.Output]),
  );
}

/** Documents a response whose body is exactly one of the given DTOs (a zod union). */
export function ApiOneOfResponse(status: number, ...dtos: ZodDto[]): MethodDecorator {
  const outputs = dtos.map((dto) => dto.Output);
  return applyDecorators(
    ApiExtraModels(...outputs),
    ApiResponse({
      status,
      schema: { oneOf: outputs.map((output) => ({ $ref: getSchemaPath(output) })) },
    }),
    recordResponseDtos(outputs),
  );
}

/**
 * Documents a response that is one of several DTOs told apart by `propertyName`, whose value in
 * each DTO is its key in `mapping` (a zod literal), as an OpenAPI `discriminator`.
 */
export function ApiDiscriminatedResponse(
  status: number,
  propertyName: string,
  mapping: Record<string, ZodDto>,
): MethodDecorator {
  const outputs = Object.entries(mapping).map(([value, dto]) => [value, dto.Output] as const);
  return applyDecorators(
    ApiExtraModels(...outputs.map(([, output]) => output)),
    ApiResponse({
      status,
      schema: {
        oneOf: outputs.map(([, output]) => ({ $ref: getSchemaPath(output) })),
        discriminator: {
          propertyName,
          mapping: Object.fromEntries(
            outputs.map(([value, output]) => [value, getSchemaPath(output)]),
          ),
        },
      },
    }),
    recordResponseDtos(outputs.map(([, output]) => output)),
  );
}
