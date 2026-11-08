import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';

void main() {
  test('equal dates are equal and share a hash code', () {
    expect(LocalDate(2026, 1, 15), LocalDate(2026, 1, 15));
    expect(LocalDate(2026, 1, 15).hashCode, LocalDate(2026, 1, 15).hashCode);
    expect(LocalDate(2026, 1, 15), isNot(LocalDate(2026, 1, 16)));
  });

  test('orders by year, then month, then day', () {
    final dates = [
      LocalDate(2026, 2, 1),
      LocalDate(2025, 12, 31),
      LocalDate(2026, 1, 31),
    ]..sort();

    expect(dates, [
      LocalDate(2025, 12, 31),
      LocalDate(2026, 1, 31),
      LocalDate(2026, 2, 1),
    ]);
  });

  test('prints and parses the API form YYYY-MM-DD', () {
    expect(LocalDate(2026, 3, 7).toString(), '2026-03-07');
    expect(LocalDate.parse('2026-03-07'), LocalDate(2026, 3, 7));
  });

  test('refuses dates that do not exist', () {
    expect(() => LocalDate(2026, 2, 29), throwsArgumentError);
    expect(() => LocalDate(2026, 13, 1), throwsArgumentError);
    expect(() => LocalDate.parse('2026-3-7'), throwsFormatException);
    expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
  });

  test('knows its weekday', () {
    expect(LocalDate(2026, 11, 10).weekday, DateTime.tuesday);
  });
}
