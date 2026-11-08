import { Logger } from '@nestjs/common';
import { LoggingNotificationSender } from './logging.sender';
import { createNotificationSender } from './notification-sender.provider';

describe('createNotificationSender', () => {
  it('without FIREBASE_SERVICE_ACCOUNT_JSON warns once and logs pushes instead of sending them', async () => {
    const logger = new Logger('test');
    const warn = jest.spyOn(logger, 'warn').mockImplementation(() => undefined);
    const log = jest.spyOn(Logger.prototype, 'log').mockImplementation(() => undefined);

    const sender = createNotificationSender(
      { serviceAccountJson: null, isProduction: false },
      logger,
    );

    expect(sender).toBeInstanceOf(LoggingNotificationSender);
    expect(warn).toHaveBeenCalledTimes(1);
    expect(warn.mock.calls[0]?.[0]).toMatch(/FIREBASE_SERVICE_ACCOUNT_JSON/);
    const reports = await sender.send(['secret-token'], {
      title: 'غياب عمر',
      body: 'private body',
      data: { type: 'ABSENCE_RECORDED' },
    });
    expect(reports).toEqual([{ token: 'secret-token', outcome: 'delivered' }]);
    expect(log).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(log.mock.calls)).not.toMatch(/secret-token|private body|عمر/);
    log.mockRestore();
  });

  it('in production a missing FIREBASE_SERVICE_ACCOUNT_JSON is logged as an error', () => {
    const logger = new Logger('test');
    const warn = jest.spyOn(logger, 'warn').mockImplementation(() => undefined);
    const error = jest.spyOn(logger, 'error').mockImplementation(() => undefined);

    const sender = createNotificationSender(
      { serviceAccountJson: null, isProduction: true },
      logger,
    );

    expect(sender).toBeInstanceOf(LoggingNotificationSender);
    expect(warn).not.toHaveBeenCalled();
    expect(error).toHaveBeenCalledTimes(1);
    expect(error.mock.calls[0]?.[0]).toMatch(/FIREBASE_SERVICE_ACCOUNT_JSON/);
  });
});
