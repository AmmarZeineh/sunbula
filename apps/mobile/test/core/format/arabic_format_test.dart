import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/core/domain/local_date.dart';

final RegExp latinDigit = RegExp('[0-9]');

void main() {
  setUpAll(initArabicFormatting);

  test('formatDayMonth leaves out the weekday', () {
    expect(formatDayMonth(LocalDate(2026, 10, 25)), '٢٥ أكتوبر');
  });

  test('formatPercent rounds to a whole percentage', () {
    expect(formatPercent(0.875), '٨٨٪');
    expect(formatPercent(0), '٠٪');
    expect(formatPercent(1), '١٠٠٪');
  });

  group('formatInt', () {
    test('writes Eastern Arabic digits', () {
      expect(formatInt(0), '٠');
      expect(formatInt(7), '٧');
      expect(formatInt(582), '٥٨٢');
    });

    test('groups thousands with the Arabic separator', () {
      expect(formatInt(6236), '٦٬٢٣٦');
      expect(formatInt(77432), '٧٧٬٤٣٢');
    });

    test('never prints a Latin digit', () {
      for (final n in [1, 10, 99, 604, 1000, 123456789]) {
        expect(formatInt(n), isNot(contains(latinDigit)), reason: '$n');
      }
    });
  });

  group('formatDate', () {
    test('writes weekday, day and month in Arabic', () {
      expect(formatDate(LocalDate(2026, 11, 10)), 'الثلاثاء، ١٠ نوفمبر');
      expect(formatDate(LocalDate(2026, 1, 2)), 'الجمعة، ٢ يناير');
    });
  });

  group('formatWeekdayDate, formatWeekday and formatMonthOf', () {
    test('write the record row forms', () {
      expect(formatWeekdayDate(LocalDate(2026, 11, 10)), 'الثلاثاء ١٠ نوفمبر');
      expect(formatWeekday(LocalDate(2026, 11, 7)), 'السبت');
      expect(formatMonthOf(DateTime.utc(2026, 9, 3, 10)), 'سبتمبر');
    });

    test('the month is the Damascus one', () {
      // 22:00Z on 31 October is already 1 November in Damascus.
      expect(formatMonthOf(DateTime.utc(2026, 10, 31, 22)), 'نوفمبر');
    });
  });

  group('formatTime', () {
    test('shows the Damascus wall-clock time with Arabic digits', () {
      // 13:05Z is 16:05 in Damascus (UTC+3).
      expect(formatTime(DateTime.utc(2026, 11, 10, 13, 5)), '٤:٠٥ م');
      expect(formatTime(DateTime.utc(2026, 11, 10, 6, 30)), '٩:٣٠ ص');
    });

    test('does not depend on the zone of the DateTime it is given', () {
      final local = DateTime.utc(2026, 11, 10, 13, 5).toLocal();

      expect(formatTime(local), '٤:٠٥ م');
    });
  });
}
