import { Global, Module } from '@nestjs/common';
import { ACCESS_READ_PORT } from '../application/access-read.port';
import { AccessPolicy } from '../application/access-policy';
import { RoleSourceRegistry } from '../application/role-source.registry';
import { PrismaAccessReadAdapter } from './prisma-access-read.adapter';

/** Authorization for every feature module: AccessPolicy and the role-source registry. */
@Global()
@Module({
  providers: [
    { provide: ACCESS_READ_PORT, useClass: PrismaAccessReadAdapter },
    AccessPolicy,
    RoleSourceRegistry,
  ],
  exports: [AccessPolicy, RoleSourceRegistry],
})
export class AccessModule {}
