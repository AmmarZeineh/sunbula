import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/core/domain/local_date.dart';

DamascusClock clockAt(String isoUtc) =>
    DamascusClock(now: () => DateTime.parse(isoUtc));

void main() {
  group('DamascusClock.today', () {
    test('at 2026-01-15T20:30Z is 2026-01-15 and at 21:30Z is 2026-01-16', () {
      expect(clockAt('2026-01-15T20:30:00Z').today(), LocalDate(2026, 1, 15));
      expect(clockAt('2026-01-15T21:30:00Z').today(), LocalDate(2026, 1, 16));
    });

    test('at 2026-07-15T20:30Z is 2026-07-15 and at 21:30Z is 2026-07-16', () {
      expect(clockAt('2026-07-15T20:30:00Z').today(), LocalDate(2026, 7, 15));
      expect(clockAt('2026-07-15T21:30:00Z').today(), LocalDate(2026, 7, 16));
    });

    test('does not depend on the zone of the DateTime it is given', () {
      // 21:30 UTC, expressed in the device's local zone, whatever it is.
      final local = DateTime.utc(2026, 1, 15, 21, 30).toLocal();

      expect(DamascusClock(now: () => local).today(), LocalDate(2026, 1, 16));
    });
  });

  test('dateOf uses the tz database, not a fixed offset', () {
    final clock = DamascusClock();

    // Until October 2022 Damascus kept UTC+2 in winter, so 21:30Z on
    // 2021-12-15 was 23:30 local, the same day. It is UTC+3 all year since.
    expect(
      clock.dateOf(DateTime.utc(2021, 12, 15, 21, 30)),
      LocalDate(2021, 12, 15),
    );
    expect(
      clock.dateOf(DateTime.utc(2026, 12, 15, 21, 30)),
      LocalDate(2026, 12, 16),
    );
  });

  test('nowUtc is the injected instant in UTC', () {
    final now = clockAt('2026-01-15T20:30:00+03:00').nowUtc();

    expect(now.isUtc, isTrue);
    expect(now, DateTime.utc(2026, 1, 15, 17, 30));
  });
}
