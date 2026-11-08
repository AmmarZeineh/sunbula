import '../../../l10n/app_localizations.dart';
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
}
