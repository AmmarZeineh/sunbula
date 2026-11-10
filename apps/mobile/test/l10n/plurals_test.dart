import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('ar'));

  test('the recitation queue count has its own words for nobody', () {
    String queue(int n) => l10n.classQueueCount(n, formatInt(n));

    expect(queue(0), 'لا أحد في قائمة التسميع');
    expect(queue(1), 'طالب واحد في قائمة التسميع');
    expect(queue(2), 'طالبان في قائمة التسميع');
    expect(queue(3), '٣ طلاب في قائمة التسميع');
    expect(queue(11), '١١ طالبًا في قائمة التسميع');
    expect(queue(100), '١٠٠ طالب في قائمة التسميع');
  });
}
