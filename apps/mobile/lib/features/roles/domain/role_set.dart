import '../../../core/domain/local_date.dart';
import '../../auth/domain/profile.dart';
import 'next_session.dart';

/// The roles the app has a home for.
enum AppRole { manager, teacher, guardian }

/// One way into the app: a role at one place. A manager has one per mosque, a
/// teacher one per circle, and a parent one for all their children.
final class RoleEntry {
  const RoleEntry({
    required this.role,
    required this.scopeId,
    required this.title,
    required this.hint,
  });

  final AppRole role;

  /// The mosque, the circle, or (for a parent) the account itself.
  final String scopeId;

  /// The mosque or circle name, or the children title.
  final String title;

  /// A one-line hint under the title, empty when unknown: the mosque's size,
  /// the circle's next session, or the children's names.
  final String hint;

  @override
  bool operator ==(Object other) =>
      other is RoleEntry &&
      other.role == role &&
      other.scopeId == scopeId &&
      other.title == title &&
      other.hint == hint;

  @override
  int get hashCode => Object.hash(role, scopeId, title, hint);

  @override
  String toString() => 'RoleEntry($role, $scopeId, $title)';
}

/// The words a [RoleSet] needs that are not data, in the app's language.
abstract interface class RoleCopy {
  /// The title of a parent's entry (أبنائي).
  String get childrenTitle;

  /// The hint under it, naming the children.
  String childrenHint(List<String> childNames);

  /// A manager's hint: the mosque's size, such as ٤ حلقات، ٥٢ طالبًا.
  String mosqueHint({required int circles, required int students});

  /// A teacher's hint: when the circle meets next.
  String nextSessionHint(NextSession next);
}

/// Every way into the app for one account, in the order the role chooser
/// shows them: mosques managed, circles taught, then the children.
final class RoleSet {
  const RoleSet._(this.entries);

  /// The entries of [profile]. [today] is the Damascus date the teacher's
  /// next session is counted from.
  factory RoleSet.of(
    Profile profile,
    RoleCopy copy, {
    required LocalDate today,
  }) {
    final managed = <RoleEntry>[];
    final taught = <RoleEntry>[];
    final children = <String>[];
    for (final role in profile.roles) {
      switch (role) {
        case ManagerRole(
          :final mosqueId,
          :final mosqueName,
          :final activeCircleCount,
          :final activeStudentCount,
        ):
          managed.add(
            RoleEntry(
              role: AppRole.manager,
              scopeId: mosqueId,
              title: mosqueName,
              hint: activeCircleCount == null || activeStudentCount == null
                  ? ''
                  : copy.mosqueHint(
                      circles: activeCircleCount,
                      students: activeStudentCount,
                    ),
            ),
          );
        case TeacherRole(
          :final circleId,
          :final circleName,
          :final scheduleDays,
        ):
          final next = scheduleDays == null
              ? null
              : nextSession(scheduleDays, today);
          taught.add(
            RoleEntry(
              role: AppRole.teacher,
              scopeId: circleId,
              title: circleName,
              hint: next == null ? '' : copy.nextSessionHint(next),
            ),
          );
        case GuardianRole(:final studentName):
          children.add(studentName);
      }
    }
    return RoleSet._(
      List.unmodifiable([
        ...managed,
        ...taught,
        if (children.isNotEmpty)
          RoleEntry(
            role: AppRole.guardian,
            scopeId: profile.accountId,
            title: copy.childrenTitle,
            hint: copy.childrenHint(children),
          ),
      ]),
    );
  }

  final List<RoleEntry> entries;

  /// More than one way in: the person chooses each time the app opens (owner
  /// rule). With exactly one, the app goes straight to its home; with none,
  /// the account has no role in the app.
  bool get needsChoice => entries.length > 1;

  /// The only entry, or null when the person must choose.
  RoleEntry? get single => entries.length == 1 ? entries.single : null;
}
