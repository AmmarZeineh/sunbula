import { Controller, Get, HttpStatus } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { createZodDto } from 'nestjs-zod';
import { z } from 'zod';
import { ApiResponseBody } from '../shared/presentation/api-docs';
import { Public } from '../shared/presentation/public.decorator';

class HealthDto extends createZodDto(z.object({ status: z.literal('ok') })) {}

@Public()
@ApiTags('health')
@Controller('health')
export class HealthController {
  @Get()
  @ApiResponseBody(HttpStatus.OK, HealthDto)
  check(): { status: 'ok' } {
    return { status: 'ok' };
  }
}
