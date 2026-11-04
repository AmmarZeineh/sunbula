import { Module } from '@nestjs/common';
import { ClsModule } from 'nestjs-cls';
import { ClsPluginTransactional } from '@nestjs-cls/transactional';
import { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { HealthController } from './health/health.controller';
import { QuranModule } from './modules/quran/quran.module';
import { IdentityModule } from './modules/identity/identity.module';
import { PrismaModule } from './shared/infrastructure/prisma/prisma.module';
import { PrismaService } from './shared/infrastructure/prisma/prisma.service';

@Module({
  imports: [
    PrismaModule,
    IdentityModule,
    QuranModule,
    ClsModule.forRoot({
      global: true,
      middleware: { mount: true },
      plugins: [
        new ClsPluginTransactional({
          imports: [PrismaModule],
          adapter: new TransactionalAdapterPrisma({ prismaInjectionToken: PrismaService }),
        }),
      ],
    }),
  ],
  controllers: [HealthController],
})
export class AppModule {}
