import { Global, Module } from '@nestjs/common';
import { loadMushafIndex } from './infrastructure/dataset.loader';
import { MUSHAF_INDEX } from './index';

@Global()
@Module({
  providers: [{ provide: MUSHAF_INDEX, useFactory: () => loadMushafIndex() }],
  exports: [MUSHAF_INDEX],
})
export class QuranModule {}
