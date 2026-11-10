import 'package:flutter/material.dart';

import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/mihrab_tab_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/presentation/class_session_screen.dart';
import '../../recitation/presentation/recitation_screen.dart';
import '../domain/role_set.dart';
import 'account_tab.dart';
import 'role_tabs.dart';

/// A role's home: its three tabs under the mihrab tab bar, opening on the
/// raised center one.
///
/// The tabs other than حسابي are filled in by the role's own screens; until
/// then each shows its header alone.
class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.entry,
    required this.name,
    required this.canSwitchRole,
    required this.signOutBlocked,
    required this.onSwitchRole,
    required this.onSignOut,
  });

  final RoleEntry entry;
  final String? name;
  final bool canSwitchRole;
  final bool signOutBlocked;
  final VoidCallback onSwitchRole;
  final VoidCallback onSignOut;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _current = roleHomeTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = roleTabs(l10n, widget.entry.role);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _current,
        children: [
          for (var i = 0; i < tabs.length; i++)
            if (i == accountTab)
              AccountTab(
                name: widget.name,
                entry: widget.entry,
                canSwitchRole: widget.canSwitchRole,
                signOutBlocked: widget.signOutBlocked,
                onSwitchRole: widget.onSwitchRole,
                onSignOut: widget.onSignOut,
              )
            else if (i == roleHomeTab && widget.entry.role == AppRole.teacher)
              ClassSessionScreen(
                circleId: widget.entry.scopeId,
                circleName: widget.entry.title,
                // Full screen above the shell, like the session summary: a
                // recitation in progress is not a place of the app to return
                // to, so it is a pushed route, not a router location.
                onStartRecitation: (student) =>
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => RecitationScreen(student: student),
                      ),
                    ),
              )
            else
              _PendingTab(
                title: i == roleHomeTab ? widget.entry.title : tabs[i].label,
              ),
        ],
      ),
      bottomNavigationBar: MihrabTabBar(
        tabs: tabs,
        centerIndex: roleHomeTab,
        currentIndex: _current,
        onTap: (index) => setState(() => _current = index),
      ),
    );
  }
}

/// A tab whose screen has not been built yet: its header on the calm ground.
class _PendingTab extends StatelessWidget {
  const _PendingTab({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [ArchedHeader(title: title)],
    );
  }
}
