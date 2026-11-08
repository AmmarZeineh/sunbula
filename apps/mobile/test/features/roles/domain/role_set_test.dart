import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';

class _Copy implements RoleCopy {
  @override
  String get childrenTitle => 'children';

  @override
  String childrenHint(List<String> childNames) => childNames.join(' + ');
}

RoleSet setOf(List<AccountRole> roles) => RoleSet.of(
  Profile(accountId: 'account-1', phone: 'p', fullName: null, roles: roles),
  _Copy(),
);

void main() {
  test('a manager enters by mosque, titled with its name', () {
    final set = setOf([
      const ManagerRole(mosqueId: 'm1', mosqueName: 'مسجد النور'),
    ]);

    expect(set.entries, [
      const RoleEntry(
        role: AppRole.manager,
        scopeId: 'm1',
        title: 'مسجد النور',
        hint: '',
      ),
    ]);
    expect(set.single, set.entries.single);
    expect(set.needsChoice, isFalse);
  });

  test('a teacher has one entry per circle, hinted with the mosque', () {
    final set = setOf([
      const TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
      ),
      const TeacherRole(
        circleId: 'c2',
        circleName: 'حلقة العصر',
        mosqueId: 'm2',
        mosqueName: 'مسجد الإيمان',
      ),
    ]);

    expect(
      [for (final e in set.entries) (e.scopeId, e.title, e.hint)],
      [
        ('c1', 'حلقة الفجر', 'مسجد النور'),
        ('c2', 'حلقة العصر', 'مسجد الإيمان'),
      ],
    );
    expect(set.needsChoice, isTrue);
    expect(set.single, isNull);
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
