import { FixedClock } from '../../../../test/support/fixed-clock';
import { InMemoryDeviceTokens } from '../../../../test/support/notification-fakes';
import { RegisterDeviceUseCase } from './register-device';
import { UnregisterDeviceUseCase } from './unregister-device';

const T1 = new Date('2026-11-04T10:00:00Z');
const T2 = new Date('2026-11-05T10:00:00Z');

function setup() {
  const clock = new FixedClock(T1);
  const devices = new InMemoryDeviceTokens();
  return {
    clock,
    devices,
    register: new RegisterDeviceUseCase(devices, clock),
    unregister: new UnregisterDeviceUseCase(devices),
  };
}

describe('device registration', () => {
  it('registers the token for the caller with the platform and the time seen', async () => {
    const { devices, register } = setup();
    await register.execute({ accountId: 'mother' }, { token: 'tok', platform: 'IOS' });
    expect([...devices.rows.values()]).toEqual([
      { accountId: 'mother', token: 'tok', platform: 'IOS', lastSeenAt: T1 },
    ]);
  });

  it('registering again refreshes lastSeenAt; a token from another account moves to the caller', async () => {
    const { clock, devices, register } = setup();
    await register.execute({ accountId: 'mother' }, { token: 'tok', platform: 'ANDROID' });
    clock.set(T2);
    await register.execute({ accountId: 'father' }, { token: 'tok', platform: 'ANDROID' });
    expect([...devices.rows.values()]).toEqual([
      { accountId: 'father', token: 'tok', platform: 'ANDROID', lastSeenAt: T2 },
    ]);
  });

  it('unregistering deletes only the caller’s own token', async () => {
    const { devices, register, unregister } = setup();
    await register.execute({ accountId: 'mother' }, { token: 'm', platform: 'ANDROID' });
    await register.execute({ accountId: 'father' }, { token: 'f', platform: 'ANDROID' });

    await unregister.execute({ accountId: 'mother' }, 'f');
    expect([...devices.rows.keys()]).toEqual(['m', 'f']);

    await unregister.execute({ accountId: 'mother' }, 'm');
    await unregister.execute({ accountId: 'mother' }, 'never-registered');
    expect([...devices.rows.keys()]).toEqual(['f']);
  });
});
