import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ClsModule } from 'nestjs-cls';
import { ClsPluginTransactional } from '@nestjs-cls/transactional';
import { TransactionalAdapterPrisma } from '@nestjs-cls/transactional-adapter-prisma';
import { HealthController } from './health/health.controller';
import { QuranModule } from './modules/quran/quran.module';
import { IdentityModule } from './modules/identity/identity.module';
import { MosquesModule } from './modules/mosques/mosques.module';
import { CirclesModule } from './modules/circles/circles.module';
import { StudentsModule } from './modules/students/students.module';
import { PaperHistoryModule } from './modules/paper-history/paper-history.module';
import { AttendanceModule } from './modules/attendance/attendance.module';
import { RecitationModule } from './modules/recitation/recitation.module';
import { ProgressModule } from './modules/progress/progress.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { DashboardModule } from './modules/dashboard/dashboard.module';
import { AccessModule } from './shared/infrastructure/access.module';
import { PrismaModule } from './shared/infrastructure/prisma/prisma.module';
import { PrismaService } from './shared/infrastructure/prisma/prisma.service';
import { RevisionsModule } from './shared/infrastructure/revisions.module';
import { SharedModule } from './shared/infrastructure/shared.module';
import { AuthGuard } from './shared/presentation/auth.guard';

@Module({
  imports: [
    SharedModule,
    PrismaModule,
    AccessModule,
    RevisionsModule,
    IdentityModule,
    MosquesModule,
    CirclesModule,
    StudentsModule,
    PaperHistoryModule,
    AttendanceModule,
    RecitationModule,
    ProgressModule,
    NotificationsModule,
    DashboardModule,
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
  providers: [{ provide: APP_GUARD, useClass: AuthGuard }],
})
export class AppModule {}
