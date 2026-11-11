import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/mihrab_tab_bar.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/profile.dart';
import '../../class_session/presentation/class_session_screen.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../parent/presentation/child_screen.dart';
import '../../parent/presentation/children_bloc.dart';
import '../../parent/presentation/children_screen.dart';
import '../../parent/presentation/guardian_recitations_screen.dart';
import '../../recitation/presentation/recitation_screen.dart';
import '../../student_record/domain/student_record_repository.dart';
import '../../student_record/presentation/circle_students_tab.dart';
import '../domain/role_set.dart';
import 'account_tab.dart';
import 'role_tabs.dart';

/// A role's home: its three tabs under the mihrab tab bar, opening on the
/// raised center one.
///
/// The tabs other than حسابي are filled in by the role's own screens; until
/// then each shows its header alone. The teacher's الطلاب tab lists the
/// circle's students; the parent's tabs show their [children] and their
/// recitations. [onOpenStudent] opens a student's page (the app pushes it as
/// a route, so back returns here).
class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.entry,
    required this.name,
    required this.canSwitchRole,
    required this.signOutBlocked,
    required this.onSwitchRole,
    required this.onSignOut,
    this.children = const [],
    this.onOpenStudent,
  });

  final RoleEntry entry;
  final String? name;
  final bool canSwitchRole;
  final bool signOutBlocked;
  final VoidCallback onSwitchRole;
  final VoidCallback onSignOut;

  /// A parent's children; empty for the other roles.
  final List<GuardianRole> children;

  /// Opens a student's page, given the id and, when known, the name.
  final void Function(String studentId, String? studentName)? onOpenStudent;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _current = roleHomeTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = roleTabs(l10n, widget.entry.role);
    final shell = Scaffold(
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
            else
              _tab(context, i, tabs[i].label),
        ],
      ),
      bottomNavigationBar: MihrabTabBar(
        tabs: tabs,
        centerIndex: roleHomeTab,
        currentIndex: _current,
        onTap: (index) => setState(() => _current = index),
      ),
    );
    if (widget.entry.role != AppRole.guardian) {
      return shell;
    }
    // Both parent tabs read the children's records, loaded once.
    return BlocProvider(
      create: (_) => ChildrenBloc(
        repository: sl<StudentRecordRepository>(),
        children: widget.children,
        mushaf: sl.getAsync<MushafRepository>(),
        clock: DamascusClock(),
      )..add(const ChildrenStarted()),
      child: shell,
    );
  }

  Widget _tab(BuildContext context, int index, String label) {
    final entry = widget.entry;
    switch ((entry.role, index)) {
      case (AppRole.teacher, roleHomeTab):
        return ClassSessionScreen(
          circleId: entry.scopeId,
          circleName: entry.title,
          // Full screen above the shell, like the session summary: a
          // recitation in progress is not a place of the app to return
          // to, so it is a pushed route, not a router location.
          onStartRecitation: (student) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => RecitationScreen(student: student),
            ),
          ),
        );
      case (AppRole.teacher, _):
        return CircleStudentsTab(
          circleId: entry.scopeId,
          circleName: entry.title,
          onOpenStudent: (id, name) => widget.onOpenStudent?.call(id, name),
        );
      case (AppRole.guardian, roleHomeTab):
        final children = widget.children;
        if (children.length == 1) {
          return ChildScreen(child: children.single, embedded: true);
        }
        return ChildrenScreen(
          onOpenChild: (id) => widget.onOpenStudent?.call(id, null),
        );
      case (AppRole.guardian, _):
        return const GuardianRecitationsScreen();
      default:
        return _PendingTab(title: index == roleHomeTab ? entry.title : label);
    }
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
