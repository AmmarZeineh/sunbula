import type { INestApplication } from '@nestjs/common';
import { ModulesContainer } from '@nestjs/core';
import type { ZodDto } from 'nestjs-zod';
import { documentedResponseDtos } from '../shared/presentation/api-docs';

/** The zod DTO classes the controllers document: request DTOs and response (`.Output`) DTOs. */
export interface DocumentedDtos {
  readonly inputs: readonly ZodDto[];
  readonly outputs: readonly ZodDto[];
}

function isZodDto(value: unknown): value is ZodDto {
  return typeof value === 'function' && 'isZodDto' in value && value.isZodDto === true;
}

type Handler = (...args: unknown[]) => unknown;

/** The handler methods of a controller class, by name. */
function handlersOf(prototype: Record<string, unknown>): [string, Handler][] {
  return Object.getOwnPropertyNames(prototype)
    .filter((name) => name !== 'constructor')
    .flatMap((name) => {
      const member = prototype[name];
      return typeof member === 'function' ? [[name, member as Handler] as [string, Handler]] : [];
    });
}

/**
 * Walks every controller of the app: a handler's parameter types give its request DTOs (bodies,
 * params, queries), and `ApiResponseBody`/`ApiOneOfResponse` record its response DTOs.
 */
export function documentedDtos(app: INestApplication): DocumentedDtos {
  const inputs = new Set<ZodDto>();
  const outputs = new Set<ZodDto>();
  for (const module of app.get(ModulesContainer).values()) {
    for (const wrapper of module.controllers.values()) {
      const controller = wrapper.metatype;
      if (typeof controller !== 'function') continue;
      const prototype = controller.prototype as Record<string, unknown>;
      for (const [name, handler] of handlersOf(prototype)) {
        const parameterTypes =
          (Reflect.getMetadata('design:paramtypes', prototype, name) as unknown[] | undefined) ??
          [];
        parameterTypes.filter(isZodDto).forEach((dto) => inputs.add(dto));
        documentedResponseDtos(handler).forEach((dto) => outputs.add(dto));
      }
    }
  }
  return { inputs: [...inputs], outputs: [...outputs] };
}
