import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/widgets/mihrab_tab_bar.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/profile.dart';
import '../../class_session/presentation/class_session_screen.dart';
import '../../manager/presentation/circle_detail_screen.dart';
import '../../manager/presentation/circle_form_screen.dart';
import '../../manager/presentation/manager_home_screen.dart';
import '../../manager/presentation/mosque_students_tab.dart';
import '../../manager/presentation/needs_attention_screen.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../parent/presentation/child_screen.dart';
import '../../parent/presentation/children_bloc.dart';
import '../../parent/presentation/children_screen.dart';
import '../../parent/presentation/guardian_recitations_screen.dart';
import '../../recitation/presentation/recitation_screen.dart';
import '../../student_record/domain/student_record_repository.dart';
import '../../student_record/presentation/circle_students_tab.dart';
import '../domain/role_set.dart';
import 'role_tabs.dart';

/// A role's home: its three tabs under the mihrab tab bar, opening on the
/// raised center one.
///
/// The teacher's الطلاب tab lists the circle's students; the parent's tabs
/// show their [children] and their recitations; the manager's show the
/// mosque's circles and its students. [onOpenStudent] opens a student's page (the app pushes it as
/// a route, so back returns here).
class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.entry,
    required this.account,
    this.children = const [],
    this.onOpenStudent,
  });

  final RoleEntry entry;

  /// The حسابي tab, the same for every role.
  final Widget account;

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
            if (i == accountTab) widget.account else _tab(context, i),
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

  void _openStudent(String studentId, String name) =>
      widget.onOpenStudent?.call(studentId, name);

  Widget _tab(BuildContext context, int index) {
    final entry = widget.entry;
    switch ((entry.role, index == roleHomeTab)) {
      case (AppRole.teacher, true):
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
      case (AppRole.teacher, false):
        return CircleStudentsTab(
          circleId: entry.scopeId,
          circleName: entry.title,
          onOpenStudent: (id, name) => widget.onOpenStudent?.call(id, name),
        );
      case (AppRole.guardian, true):
        final children = widget.children;
        if (children.length == 1) {
          return ChildScreen(child: children.single, embedded: true);
        }
        return ChildrenScreen(
          onOpenChild: (id) => widget.onOpenStudent?.call(id, null),
        );
      case (AppRole.guardian, false):
        return const GuardianRecitationsScreen();
      case (AppRole.manager, true):
        return ManagerHomeScreen(
          mosqueId: entry.scopeId,
          mosqueName: entry.title,
          onOpenCircle: (circle) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CircleDetailScreen(
                mosqueId: entry.scopeId,
                circleId: circle.circleId,
                circleName: circle.name,
                summary: circle,
                onOpenStudent: _openStudent,
              ),
            ),
          ),
          onAddCircle: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CircleFormScreen.add(
                mosqueId: entry.scopeId,
                mosqueName: entry.title,
              ),
            ),
          ),
          onOpenAttention: (attention) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => NeedsAttentionScreen(
                attention: attention,
                onOpenStudent: _openStudent,
              ),
            ),
          ),
        );
      case (AppRole.manager, false):
        return MosqueStudentsTab(
          mosqueId: entry.scopeId,
          mosqueName: entry.title,
          onOpenStudent: _openStudent,
        );
    }
  }
}
