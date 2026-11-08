import '../../../core/design/icons.dart';
import '../../../core/design/widgets/mihrab_tab_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/role_set.dart';

/// The three destinations of a role's tab bar, right to left; the role's home
/// is the raised center one. The parent's follow `m-parent.html`.
List<MihrabTab> roleTabs(AppLocalizations l10n, AppRole role) => [
  switch (role) {
    AppRole.manager || AppRole.teacher => MihrabTab(
      icon: SunbulaIcons.people,
      label: l10n.tabStudents,
    ),
    AppRole.guardian => MihrabTab(
      icon: SunbulaIcons.recitations,
      label: l10n.tabRecitations,
    ),
  },
  switch (role) {
    AppRole.manager => MihrabTab(
      icon: SunbulaIcons.mosque,
      label: l10n.tabMosque,
    ),
    AppRole.teacher => MihrabTab(
      icon: SunbulaIcons.circle,
      label: l10n.tabCircle,
    ),
    AppRole.guardian => MihrabTab(
      icon: SunbulaIcons.people,
      label: l10n.tabChildren,
    ),
  },
  MihrabTab(icon: SunbulaIcons.person, label: l10n.tabAccount),
];

/// The index of the role's home in [roleTabs].
const int roleHomeTab = 1;

/// The index of the account in [roleTabs].
const int accountTab = 2;
