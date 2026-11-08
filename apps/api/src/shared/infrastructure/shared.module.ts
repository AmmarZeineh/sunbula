import { Global, Module } from '@nestjs/common';
import { CLOCK } from '../domain/clock';
import { APP_CONFIG, loadConfig } from './config';
import { SystemClock } from './system-clock';

/** Process-wide providers: validated configuration and the clock. */
@Global()
@Module({
  providers: [
    { provide: APP_CONFIG, useFactory: () => loadConfig() },
    { provide: CLOCK, useClass: SystemClock },
  ],
  exports: [APP_CONFIG, CLOCK],
})
export class SharedModule {}
