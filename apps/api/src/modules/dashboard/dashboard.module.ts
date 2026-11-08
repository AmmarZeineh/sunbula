import { Module } from '@nestjs/common';
import { DASHBOARD_READ } from './application/dashboard-read.port';
import { MosqueOverviewQuery } from './application/mosque-overview.query';
import { NeedsAttentionQuery } from './application/needs-attention.query';
import { PrismaDashboardRead } from './infrastructure/prisma-dashboard-read';
import { DashboardController } from './presentation/dashboard.controller';

/** The mushaf, the clock, and the access policy come from global modules. */
@Module({
  controllers: [DashboardController],
  providers: [
    { provide: DASHBOARD_READ, useClass: PrismaDashboardRead },
    MosqueOverviewQuery,
    NeedsAttentionQuery,
  ],
})
export class DashboardModule {}
