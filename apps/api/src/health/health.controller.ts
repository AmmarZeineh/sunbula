import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { createZodDto } from 'nestjs-zod';
import { z } from 'zod';
import { Public } from '../shared/presentation/public.decorator';

class HealthDto extends createZodDto(z.object({ status: z.literal('ok') })) {}

@Public()
@ApiTags('health')
@Controller('health')
export class HealthController {
  @Get()
  @ApiOkResponse({ type: HealthDto.Output })
  check(): { status: 'ok' } {
    return { status: 'ok' };
  }
}
