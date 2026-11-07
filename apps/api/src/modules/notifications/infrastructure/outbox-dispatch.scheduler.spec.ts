import { SchedulerRegistry } from '@nestjs/schedule';
import type { AppConfig } from '../../../shared/infrastructure/config';
import type { OutboxDispatcher } from '../application/outbox-dispatcher';
import { OutboxDispatchScheduler } from './outbox-dispatch.scheduler';

function setup(outboxDispatchEnabled: boolean) {
  const registry = new SchedulerRegistry();
  const tick = jest.fn<Promise<void>, []>().mockResolvedValue(undefined);
  const scheduler = new OutboxDispatchScheduler(
    registry,
    { tick } as unknown as OutboxDispatcher,
    { outboxDispatchEnabled } as AppConfig,
  );
  return { registry, tick, scheduler };
}

describe('OutboxDispatchScheduler', () => {
  beforeEach(() => jest.useFakeTimers());
  afterEach(() => jest.useRealTimers());

  it('ticks the dispatcher every 10 seconds', () => {
    const { registry, tick, scheduler } = setup(true);
    scheduler.onApplicationBootstrap();

    jest.advanceTimersByTime(9_999);
    expect(tick).not.toHaveBeenCalled();
    jest.advanceTimersByTime(1);
    expect(tick).toHaveBeenCalledTimes(1);
    jest.advanceTimersByTime(20_000);
    expect(tick).toHaveBeenCalledTimes(3);
    expect(registry.getIntervals()).toEqual(['outbox-dispatch']);
    registry.deleteInterval('outbox-dispatch');
  });

  it('does nothing when OUTBOX_DISPATCH_ENABLED is false', () => {
    const { registry, tick, scheduler } = setup(false);
    scheduler.onApplicationBootstrap();

    jest.advanceTimersByTime(60_000);
    expect(tick).not.toHaveBeenCalled();
    expect(registry.getIntervals()).toEqual([]);
  });
});
