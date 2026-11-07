import { HttpStatus } from '@nestjs/common';
import { inviteWithheldResponseSchema, issuedInviteSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';
import { ApiOneOfResponse } from './api-docs';

/** An invite ready to send via wa.me; shared by the manager, teacher and guardian flows. */
export class IssuedInviteDto extends createZodDto(issuedInviteSchema) {}
export class InviteWithheldDto extends createZodDto(inviteWithheldResponseSchema) {}

/** Documents an explicit reissue endpoint: 201 with a fresh invite or `{ inviteWithheld }`. */
export function ApiReissuedInviteResponse(): MethodDecorator {
  return ApiOneOfResponse(HttpStatus.CREATED, IssuedInviteDto.Output, InviteWithheldDto.Output);
}
