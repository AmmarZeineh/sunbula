import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../time/damascus_clock.dart';
import '../domain/local_date.dart';

/// Loads intl's Arabic date names. Call once before the first [formatDate] or
/// [formatTime] (main does; outside a running app, tests do).
Future<void> initArabicFormatting() => initializeDateFormatting(_locale);

/// [n] in Eastern Arabic digits with the Arabic thousands separator: ٦٬٢٣٦.
String formatInt(int n) =>
    _arabicDigits(NumberFormat.decimalPattern(_locale).format(n));

/// Weekday, day and month: الثلاثاء، ١٠ نوفمبر.
String formatDate(LocalDate date) => _arabicDigits(
  DateFormat(
    'EEEE، d MMMM',
    _locale,
  ).format(DateTime.utc(date.year, date.month, date.day)),
);

/// The Damascus wall-clock time of [instant], in 12-hour form: ٤:٠٥ م.
String formatTime(DateTime instant) =>
    _arabicDigits(DateFormat('h:mm a', _locale).format(damascusTime(instant)));

const String _locale = 'ar';

/// intl's `ar` locale prints Latin digits and separators; the app shows
/// Eastern Arabic ones whatever intl prints.
String _arabicDigits(String text) {
  final out = StringBuffer();
  for (final unit in text.codeUnits) {
    if (unit >= _zero && unit <= _zero + 9) {
      out.writeCharCode(_arabicZero + unit - _zero);
    } else if (unit == _comma) {
      out.writeCharCode(_arabicThousands);
    } else if (unit == _dot) {
      out.writeCharCode(_arabicDecimal);
    } else {
      out.writeCharCode(unit);
    }
  }
  return out.toString();
}

const int _zero = 0x30;
const int _comma = 0x2C;
const int _dot = 0x2E;
const int _arabicZero = 0x0660;
const int _arabicThousands = 0x066C;
const int _arabicDecimal = 0x066B;
