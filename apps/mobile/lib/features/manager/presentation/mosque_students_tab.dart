import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_page_route.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/header_icon_button.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'guardian_invite_screen.dart';
import 'manager_error_message.dart';
import 'mosque_students_bloc.dart';
import 'receive_transfer_screen.dart';
import 'transfer_code_screen.dart';

/// The manager's الطلاب tab (manager-home.html, B): every student of the
/// mosque with a search by name and a chip per circle. Tapping a student
/// offers their record, a new invite for a guardian, and a transfer code;
/// the header's control takes a student in from another mosque.
///
/// [bloc] is for tests; the app builds its own.
class MosqueStudentsTab extends StatelessWidget {
  const MosqueStudentsTab({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.onOpenStudent,
    this.bloc,
  });

  final String mosqueId;
  final String mosqueName;
  final void Function(String studentId, String name) onOpenStudent;
  final MosqueStudentsBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _View(tab: this);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => MosqueStudentsBloc(
        repository: sl<ManagerRepository>(),
        mosqueId: mosqueId,
      )..add(const MosqueStudentsLoaded()),
      child: view,
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.tab});

  final MosqueStudentsTab tab;

  Future<void> _reload(BuildContext context) {
    final done = Completer<void>();
    context.read<MosqueStudentsBloc>().add(MosqueStudentsLoaded(done: done));
    return done.future;
  }

  Future<void> _receive(BuildContext context) async {
    final bloc = context.read<MosqueStudentsBloc>();
    final circles = switch (bloc.state) {
      MosqueStudentsReady(:final circles) => circles,
      _ => const <Circle>[],
    };
    final received = await pushPage<bool>(
      context,
      (_) => ReceiveTransferScreen(mosqueId: tab.mosqueId, circles: circles),
    );
    if (received ?? false) {
      bloc.add(const MosqueStudentsLoaded());
    }
  }

  Future<void> _actions(BuildContext context, MosqueStudent student) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final choice = await showSunbulaSheet<_Action>(
      context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SunbulaSpace.gutter,
            SunbulaSpace.md,
            SunbulaSpace.gutter,
            SunbulaSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetGrab(),
              Text(
                student.fullName,
                style: SunbulaType.cardTitle.copyWith(color: SunbulaColors.ink),
              ),
              const SizedBox(height: SunbulaSpace.sm),
              for (final (action, icon, label) in [
                (
                  _Action.record,
                  SunbulaIcons.recitations,
                  l10n.studentActionRecord,
                ),
                (_Action.invite, SunbulaIcons.invite, l10n.studentActionInvite),
                (
                  _Action.transfer,
                  SunbulaIcons.swap,
                  l10n.studentActionTransfer,
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon, color: SunbulaColors.emerald),
                  title: Text(
                    label,
                    style: SunbulaType.body.copyWith(color: SunbulaColors.ink),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(action),
                ),
            ],
          ),
        ),
      ),
    );
    switch (choice) {
      case _Action.record:
        tab.onOpenStudent(student.id, student.fullName);
      case _Action.invite:
        await navigator.push<void>(
          SunbulaPageRoute(
            builder: (_) => GuardianInviteScreen(student: student),
          ),
        );
      case _Action.transfer:
        await navigator.push<void>(
          SunbulaPageRoute(
            builder: (_) => TransferCodeScreen(student: student),
          ),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MosqueStudentsBloc, MosqueStudentsState>(
      builder: (context, state) {
        final count = switch (state) {
          MosqueStudentsReady(:final students) => students.length,
          _ => null,
        };
        final header = ArchedHeader(
          title: l10n.mosqueStudentsTitle,
          subtitle: count == null
              ? tab.mosqueName
              : l10n.mosqueStudentsSubtitle(
                  tab.mosqueName,
                  l10n.roleHintStudents(count, formatInt(count)),
                ),
          trailing: HeaderIconButton(
            icon: SunbulaIcons.receive,
            label: l10n.receiveTitle,
            onPressed: () => _receive(context),
          ),
          children: [
            if (state is MosqueStudentsReady) ...[
              _SearchField(
                onChanged: (query) => context.read<MosqueStudentsBloc>().add(
                  MosqueStudentsSearched(query),
                ),
              ),
              const SizedBox(height: SunbulaSpace.sm),
            ],
          ],
        );
        return StateSwitcher(
          kind: state.runtimeType,
          entrance: state is MosqueStudentsReady,
          child: switch (state) {
            MosqueStudentsLoading() => Column(
              children: [
                header,
                const Expanded(
                  child: Shimmer(
                    child: SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: ShimmerRows(count: 5),
                    ),
                  ),
                ),
              ],
            ),
            MosqueStudentsFailed(:final error) => ListView(
              padding: EdgeInsets.zero,
              children: [
                header,
                FailureView(
                  kind: managerFailureKind(error),
                  message: l10n.studentsLoadFailed,
                  onRetry: () => _reload(context),
                ),
              ],
            ),
            final MosqueStudentsReady ready => RefreshIndicator(
              color: SunbulaColors.emerald,
              onRefresh: () => _reload(context).catchError((Object _) {}),
              child: ListView(
                padding: EdgeInsets.only(
                  bottom:
                      MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
                ),
                children: [
                  header,
                  if (ready.circles.length > 1)
                    _CircleChips(
                      circles: ready.circles,
                      selected: ready.circleId,
                      onSelected: (id) => context
                          .read<MosqueStudentsBloc>()
                          .add(MosqueStudentsFiltered(id)),
                    ),
                  if (ready.shown.isEmpty)
                    EmptyState(
                      icon: SunbulaIcons.search,
                      title: ready.students.isEmpty
                          ? l10n.classNoStudents
                          : l10n.studentsNoMatch,
                      body: '',
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SunbulaSpace.gutter,
                      ),
                      child: Column(
                        children: [
                          for (final (i, student) in ready.shown.indexed) ...[
                            if (i > 0) const Divider(),
                            EntranceItem(
                              key: ValueKey(student.id),
                              index: i,
                              child: _StudentRow(
                                student: student,
                                circleName: ready.circleNameOf(
                                  student.circleId,
                                ),
                                onTap: () => _actions(context, student),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

enum _Action { record, invite, transfer }

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: SunbulaType.input.copyWith(color: SunbulaColors.ink),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: SunbulaColors.ivory,
        hintText: l10n.studentsSearchHint,
        hintStyle: SunbulaType.input.copyWith(color: SunbulaColors.hint),
        prefixIcon: const Icon(
          SunbulaIcons.search,
          size: 18,
          color: SunbulaColors.mute,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SunbulaRadius.button),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CircleChips extends StatelessWidget {
  const _CircleChips({
    required this.circles,
    required this.selected,
    required this.onSelected,
  });

  final List<Circle> circles;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.gutter,
        SunbulaSpace.md,
        SunbulaSpace.gutter,
        SunbulaSpace.xs,
      ),
      child: Row(
        children: [
          for (final (id, label) in [
            (null, l10n.studentsAll),
            for (final circle in circles) (circle.id, circle.name),
          ]) ...[
            ChoiceChip(
              label: Text(label),
              selected: selected == id,
              onSelected: (_) => onSelected(id),
              showCheckmark: false,
              labelStyle: SunbulaType.label.copyWith(
                color: selected == id
                    ? SunbulaColors.surface
                    : SunbulaColors.ink,
              ),
              selectedColor: SunbulaColors.emerald,
              backgroundColor: SunbulaColors.surface,
              side: BorderSide(
                color: selected == id
                    ? SunbulaColors.emerald
                    : SunbulaColors.rule,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.circleName,
    required this.onTap,
  });

  final MosqueStudent student;
  final String? circleName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final where = circleName ?? l10n.studentNoCircle;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SunbulaSpace.xs,
              vertical: 10,
            ),
            child: Row(
              children: [
                MonogramAvatar(student.fullName),
                const SizedBox(width: SunbulaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: SunbulaType.name.copyWith(
                          color: student.active
                              ? SunbulaColors.ink
                              : SunbulaColors.mute,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        student.active
                            ? where
                            : '$where · ${l10n.studentInactive}',
                        style: SunbulaType.caption.copyWith(
                          color: SunbulaColors.mute,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  SunbulaIcons.forward,
                  size: 14,
                  color: SunbulaColors.mute,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
