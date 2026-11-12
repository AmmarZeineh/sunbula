import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/features/roles/domain/next_session.dart';
import 'package:sunbula/features/roles/presentation/l10n_role_copy.dart';

import '../../auth/auth_harness.dart';

void main() {
  setUpAll(initArabicFormatting);

  final copy = L10nRoleCopy(arabic);

  test('counts circles with the Arabic number forms', () {
    String circles(int n) => arabic.roleHintCircles(n, formatInt(n));

    expect(circles(1), 'حلقة واحدة');
    expect(circles(2), 'حلقتان');
    expect(circles(3), '٣ حلقات');
    expect(circles(10), '١٠ حلقات');
    expect(circles(11), '١١ حلقة');
    expect(circles(99), '٩٩ حلقة');
    expect(circles(100), '١٠٠ حلقة');
  });

  test('counts students with the Arabic number forms', () {
    String students(int n) => arabic.roleHintStudents(n, formatInt(n));

    expect(students(1), 'طالب واحد');
    expect(students(2), 'طالبان');
    expect(students(3), '٣ طلاب');
    expect(students(10), '١٠ طلاب');
    expect(students(11), '١١ طالبًا');
    expect(students(52), '٥٢ طالبًا');
    expect(students(100), '١٠٠ طالب');
    expect(students(1250), '١٬٢٥٠ طالبًا');
  });

  test("a manager's hint is the mockup's", () {
    expect(copy.mosqueHint(circles: 4, students: 52), '٤ حلقات، ٥٢ طالبًا');
    expect(copy.mosqueHint(circles: 1, students: 2), 'حلقة واحدة، طالبان');
  });

  test("a teacher's hint names today, tomorrow or the weekday", () {
    expect(
      copy.nextSessionHint(const NextSession(daysAhead: 0, weekday: 2)),
      'الجلسة القادمة: اليوم',
    );
    expect(
      copy.nextSessionHint(const NextSession(daysAhead: 1, weekday: 3)),
      'الجلسة القادمة: غدًا',
    );
    const names = [
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
    ];
    for (var day = 0; day < 7; day++) {
      expect(
        copy.nextSessionHint(NextSession(daysAhead: 3, weekday: day)),
        'الجلسة القادمة: ${names[day]}',
      );
    }
  });

  test("a parent's hint names the children", () {
    expect(copy.childrenHint(['أحمد', 'سارة']), 'أحمد، سارة');
  });
}
