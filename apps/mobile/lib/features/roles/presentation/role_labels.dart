import 'package:flutter/widgets.dart';

import '../../../core/design/icons.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/role_set.dart';

/// The name of [role] on a role card, such as أستاذ.
String roleLabel(AppLocalizations l10n, AppRole role) => switch (role) {
  AppRole.manager => l10n.roleManager,
  AppRole.teacher => l10n.roleTeacher,
  AppRole.guardian => l10n.roleGuardian,
};

/// The icon of [role]: the role's center tab.
IconData roleIcon(AppRole role) => switch (role) {
  AppRole.manager => SunbulaIcons.mosque,
  AppRole.teacher => SunbulaIcons.circle,
  AppRole.guardian => SunbulaIcons.person,
};
