import { deviceTokenParamsSchema, registerDeviceRequestSchema } from 'contracts';
import { createZodDto } from 'nestjs-zod';

export class RegisterDeviceDto extends createZodDto(registerDeviceRequestSchema) {}
export class DeviceTokenParamsDto extends createZodDto(deviceTokenParamsSchema) {}
