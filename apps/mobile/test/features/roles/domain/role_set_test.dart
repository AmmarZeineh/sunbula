import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/roles/domain/next_session.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';

class _Copy implements RoleCopy {
  @override
  String get childrenTitle => 'children';

  @override
  String childrenHint(List<String> childNames) => childNames.join(' + ');

  @override
  String mosqueHint({required int circles, required int students}) =>
      '$circles circles, $students students';

  @override
  String nextSessionHint(NextSession next) =>
      'in ${next.daysAhead} on ${next.weekday}';
}

/// A Tuesday.
final LocalDate _today = LocalDate(2026, 11, 10);

RoleSet setOf(List<AccountRole> roles) => RoleSet.of(
  Profile(accountId: 'account-1', phone: 'p', fullName: null, roles: roles),
  _Copy(),
  today: _today,
);

void main() {
  test('a manager enters by mosque, hinted with its size', () {
    final set = setOf([
      const ManagerRole(
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
        activeCircleCount: 4,
        activeStudentCount: 52,
      ),
    ]);

    expect(set.entries, [
      const RoleEntry(
        role: AppRole.manager,
        scopeId: 'm1',
        title: 'مسجد النور',
        hint: '4 circles, 52 students',
      ),
    ]);
    expect(set.single, set.entries.single);
    expect(set.needsChoice, isFalse);
  });

  test('a teacher has one entry per circle, hinted with the next session', () {
    final set = setOf([
      const TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
        scheduleDays: [2],
      ),
      const TeacherRole(
        circleId: 'c2',
        circleName: 'حلقة العصر',
        mosqueId: 'm2',
        mosqueName: 'مسجد الإيمان',
        scheduleDays: [6],
      ),
    ]);

    expect(
      [for (final e in set.entries) (e.scopeId, e.title, e.hint)],
      [('c1', 'حلقة الفجر', 'in 0 on 2'), ('c2', 'حلقة العصر', 'in 4 on 6')],
    );
    expect(set.needsChoice, isTrue);
    expect(set.single, isNull);
  });

  test('unknown summaries (a profile saved by an older app) and a circle '
      'with no class days have no hint', () {
    final set = setOf([
      const ManagerRole(mosqueId: 'm1', mosqueName: 'مسجد النور'),
      const TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
      ),
      const TeacherRole(
        circleId: 'c2',
        circleName: 'حلقة العصر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
        scheduleDays: [],
      ),
    ]);

    expect([for (final e in set.entries) e.hint], ['', '', '']);
  });

  test('a parent has one entry for all children, naming them', () {
    final set = setOf([
      const GuardianRole(studentId: 's1', studentName: 'أحمد'),
      const GuardianRole(studentId: 's2', studentName: 'سارة'),
    ]);

    expect(set.entries, [
      const RoleEntry(
        role: AppRole.guardian,
        scopeId: 'account-1',
        title: 'children',
        hint: 'أحمد + سارة',
      ),
    ]);
  });

  test('entries run managed mosques, circles, then children', () {
    final set = setOf([
      const GuardianRole(studentId: 's1', studentName: 'أحمد'),
      const TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
      ),
      const ManagerRole(mosqueId: 'm1', mosqueName: 'مسجد النور'),
    ]);

    expect(
      [for (final e in set.entries) e.role],
      [AppRole.manager, AppRole.teacher, AppRole.guardian],
    );
  });

  test('no roles, no entries', () {
    final set = setOf(const []);

    expect(set.entries, isEmpty);
    expect(set.single, isNull);
    expect(set.needsChoice, isFalse);
  });
}
