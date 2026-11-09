import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/next_session.dart';
import '../domain/role_set.dart';

/// [RoleCopy] in the app's language.
class L10nRoleCopy implements RoleCopy {
  const L10nRoleCopy(this._l10n);

  final AppLocalizations _l10n;

  @override
  String get childrenTitle => _l10n.roleChildrenTitle;

  @override
  String childrenHint(List<String> childNames) =>
      childNames.join(_l10n.listSeparator);

  @override
  String mosqueHint({required int circles, required int students}) =>
      _l10n.roleHintMosque(
        _l10n.roleHintCircles(circles, formatInt(circles)),
        _l10n.roleHintStudents(students, formatInt(students)),
      );

  @override
  String nextSessionHint(NextSession next) =>
      _l10n.roleHintNextSession(switch (next.daysAhead) {
        0 => _l10n.roleHintToday,
        1 => _l10n.roleHintTomorrow,
        _ => _l10n.weekdayName('${next.weekday}'),
      });
}
