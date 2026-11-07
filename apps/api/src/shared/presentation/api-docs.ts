import { applyDecorators, type Type } from '@nestjs/common';
import { ApiExtraModels, ApiResponse, getSchemaPath } from '@nestjs/swagger';
import { errorResponseSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

/** The body of every error response, documented once as a shared component. */
export class ErrorResponseDto extends createZodDto(errorResponseSchema) {}

/**
 * Documents a response whose body is exactly one of the given DTOs (a zod union, which cannot be
 * a DTO class itself). Pass each DTO's `.Output`.
 */
export function ApiOneOfResponse(status: number, ...types: Type[]): MethodDecorator {
  return applyDecorators(
    ApiExtraModels(...types),
    ApiResponse({
      status,
      schema: { oneOf: types.map((type) => ({ $ref: getSchemaPath(type) })) },
    }),
  );
}
