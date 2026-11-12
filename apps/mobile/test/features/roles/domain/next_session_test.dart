import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/features/roles/domain/next_session.dart';

void main() {
  // Sunday 8 November 2026 to Saturday 14 November 2026.
  final sunday = LocalDate(2026, 11, 8);
  final tuesday = LocalDate(2026, 11, 10);
  final saturday = LocalDate(2026, 11, 14);

  test('a class day today is today', () {
    expect(
      nextSession([0, 2, 4], tuesday),
      const NextSession(daysAhead: 0, weekday: 2),
    );
    expect(
      nextSession([0], sunday),
      const NextSession(daysAhead: 0, weekday: 0),
    );
  });

  test('otherwise the next class day, counted in days', () {
    expect(
      nextSession([3], tuesday),
      const NextSession(daysAhead: 1, weekday: 3),
    );
    expect(
      nextSession([6], tuesday),
      const NextSession(daysAhead: 4, weekday: 6),
    );
  });

  test('wraps over the end of the week', () {
    expect(
      nextSession([1], saturday),
      const NextSession(daysAhead: 2, weekday: 1),
    );
    expect(
      nextSession([2], LocalDate(2026, 11, 11)),
      const NextSession(daysAhead: 6, weekday: 2),
    );
  });

  test('no class days, no next session', () {
    expect(nextSession(const [], tuesday), isNull);
  });
}
