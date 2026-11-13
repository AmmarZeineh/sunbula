import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/count_up.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/raised_by.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/recitation_grade.dart';
import '../../class_session/presentation/class_labels.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/presentation/renderer/mistake_colors.dart';
import '../domain/recitation_draft.dart';
import 'range_sheet.dart';
import 'recitation_bloc.dart';
import 'recitation_labels.dart';

/// "ختام التسميع": the range, the pages and mistakes counted, one grade, a
/// note for the parents and the save button. It fills the screen like the
/// mockup and pops with true once the recitation is saved.
///
/// It expects a [RecitationBloc] above it, in progress.
class RecitationSummarySheet extends StatefulWidget {
  const RecitationSummarySheet({super.key, required this.studentName});

  final String studentName;

  @override
  State<RecitationSummarySheet> createState() => _RecitationSummarySheetState();
}

class _RecitationSummarySheetState extends State<RecitationSummarySheet> {
  late final TextEditingController _note = TextEditingController(
    text: switch (context.read<RecitationBloc>().state) {
      RecitationInProgress(:final draft) => draft.note,
      _ => '',
    },
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<RecitationBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<RecitationBloc, RecitationState>(
          listenWhen: (previous, current) =>
              current is RecitationInProgress &&
              current.saved &&
              !(previous is RecitationInProgress && previous.saved),
          listener: (context, state) => Navigator.of(context).pop(true),
        ),
        BlocListener<RecitationBloc, RecitationState>(
          listenWhen: (previous, current) =>
              current is RecitationInProgress &&
              current.saveFailure != null &&
              !(previous is RecitationInProgress &&
                  identical(previous.saveFailure, current.saveFailure)),
          listener: (context, state) {
            SunbulaSnackbar.show(context, title: l10n.error_UNKNOWN);
            bloc.add(const SaveFailureShown());
          },
        ),
        BlocListener<RecitationBloc, RecitationState>(
          listenWhen: (previous, current) =>
              current is RecitationInProgress &&
              current.droppedNotice != null &&
              !(previous is RecitationInProgress &&
                  previous.droppedNotice == current.droppedNotice),
          listener: (context, state) {
            final count = (state as RecitationInProgress).droppedNotice!;
            SunbulaSnackbar.show(
              context,
              title: l10n.recitationDroppedNotice(count, formatInt(count)),
            );
            bloc.add(const NoticeShown());
          },
        ),
      ],
      child: BlocBuilder<RecitationBloc, RecitationState>(
        builder: (context, state) {
          if (state is! RecitationInProgress) {
            return const SizedBox.shrink();
          }
          return ArchVeil(
            busy: state.saving,
            label: l10n.recitationSaving,
            child: Scaffold(
              backgroundColor: SunbulaColors.ivory,
              body: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: _Body(
                        state: state,
                        studentName: widget.studentName,
                        noteController: _note,
                      ),
                    ),
                  ),
                  _Footer(draft: state.draft),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.studentName,
    required this.noteController,
  });

  final RecitationInProgress state;
  final String studentName;
  final TextEditingController noteController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<RecitationBloc>();
    final draft = state.draft;
    final counts = {
      for (final type in MistakeType.values)
        type: draft.marks.values.where((t) => t == type).length,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArchedHeader(
          title: l10n.recitationSummaryTitle,
          subtitle: studentName,
          trailing: _CloseButton(
            label: l10n.feedbackClose,
            onTap: () => Navigator.of(context).pop(),
          ),
          children: [
            _RangeLine(
              draft: draft,
              onEdit: () => _editRange(context, bloc, draft),
            ),
          ],
        ),
        RaisedBy(
          overlap: 18,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: _Tile(
                    value: draft.pages.length,
                    label: l10n.recitationStatPages(draft.pages.length),
                  ),
                ),
                const SizedBox(width: SunbulaSpace.sm),
                Expanded(
                  child: _Tile(
                    value: draft.marks.length,
                    label: l10n.recitationStatMistakes(draft.marks.length),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (draft.marks.isNotEmpty) ...[
                const SizedBox(height: SunbulaSpace.md),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final MapEntry(key: type, value: count)
                        in counts.entries)
                      if (count > 0)
                        _TypePill(
                          type: type,
                          text: l10n.recitationTypeCount(
                            mistakeLabel(l10n, type),
                            formatInt(count),
                          ),
                        ),
                  ],
                ),
              ],
              FieldErrorSlot(
                draft.tooManyMistakes ? l10n.recitationTooManyMistakes : null,
              ),
              const SizedBox(height: SunbulaSpace.lg),
              Text(
                l10n.recitationGradeTitle,
                style: SunbulaType.small.copyWith(
                  color: SunbulaColors.mute,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: SunbulaSpace.sm),
              _Grades(
                selected: draft.grade,
                onChosen: (grade) => bloc.add(GradeChosen(grade)),
              ),
              const SizedBox(height: SunbulaSpace.lg),
              SunbulaTextField(
                label: l10n.recitationNoteLabel,
                controller: noteController,
                keyboardType: TextInputType.multiline,
                minLines: 3,
                maxLines: 6,
                error: draft.noteTooLong
                    ? FieldError(l10n.recitationNoteTooLong)
                    : null,
                onChanged: (text) => bloc.add(NoteChanged(text)),
              ),
              if (draft.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: SunbulaSpace.xs),
                  child: Text(
                    l10n.recitationNoteCounter(
                      formatInt(draft.note.length),
                      formatInt(recitationNoteMaxLength),
                    ),
                    textAlign: TextAlign.end,
                    style: SunbulaType.caption.copyWith(
                      color: draft.noteTooLong
                          ? SunbulaColors.rose
                          : SunbulaColors.mute,
                    ),
                  ),
                ),
              const SizedBox(height: SunbulaSpace.lg),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editRange(
    BuildContext context,
    RecitationBloc bloc,
    RecitationDraft draft,
  ) async {
    final range = await showSunbulaSheet<AyahRange>(
      context,
      builder: (_) =>
          RangeSheet(mushaf: bloc.mushaf, initial: draft.range(bloc.mushaf)),
    );
    if (range != null) {
      bloc.add(RangeEdited(range));
    }
  }
}

/// "من النبإ ١ إلى النبإ ٤٠" with the button that edits it.
class _RangeLine extends StatelessWidget {
  const _RangeLine({required this.draft, required this.onEdit});

  final RecitationDraft draft;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mushaf = context.read<RecitationBloc>().mushaf;
    final range = draft.range(mushaf);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.recitationRangeLine(
              mushaf.surah(range.from.surah).nameAr,
              formatInt(range.from.ayah),
              mushaf.surah(range.to.surah).nameAr,
              formatInt(range.to.ayah),
            ),
            style: SunbulaType.nameLarge.copyWith(
              color: SunbulaColors.goldPale,
            ),
          ),
        ),
        const SizedBox(width: SunbulaSpace.sm),
        Semantics(
          button: true,
          child: InkWell(
            key: const ValueKey('edit-range'),
            onTap: onEdit,
            borderRadius: BorderRadius.circular(SunbulaRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(SunbulaRadius.pill),
                  border: Border.all(
                    color: SunbulaColors.goldPale.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SunbulaSpace.md,
                    vertical: 6,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      l10n.recitationEditRange,
                      style: SunbulaType.buttonSmall.copyWith(
                        color: SunbulaColors.goldPale,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: SunbulaColors.goldPale.withValues(alpha: 0.35),
                ),
              ),
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  SunbulaIcons.close,
                  size: 15,
                  color: SunbulaColors.goldPale,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white tile with a big number over its label.
class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.surface,
        borderRadius: BorderRadius.circular(SunbulaRadius.field),
        border: Border.all(color: SunbulaColors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            CountUp(
              value: value,
              format: formatInt,
              style: SunbulaType.number.copyWith(color: SunbulaColors.night),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({required this.type, required this.text});

  final MistakeType type;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mistakeTint(type),
        borderRadius: BorderRadius.circular(SunbulaRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          text,
          style: SunbulaType.caption.copyWith(color: mistakeInk(type)),
        ),
      ),
    );
  }
}

/// The four grades as one segmented control on the leaf tint.
class _Grades extends StatelessWidget {
  const _Grades({required this.selected, required this.onChosen});

  final RecitationGrade? selected;
  final ValueChanged<RecitationGrade> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.leaf,
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final grade in RecitationGrade.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selected == grade,
                  // Its own Material, so the lit color shows over the tint
                  // behind the control.
                  child: Material(
                    color: selected == grade
                        ? SunbulaColors.night
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                    child: InkWell(
                      key: ValueKey('grade-${grade.wireName}'),
                      onTap: () => onChosen(grade),
                      borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                gradeLabel(l10n, grade),
                                maxLines: 1,
                                style: SunbulaType.label.copyWith(
                                  color: selected == grade
                                      ? SunbulaColors.goldPale
                                      : SunbulaColors.night,
                                  fontWeight: selected == grade
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The save button, and what it does without a connection.
class _Footer extends StatelessWidget {
  const _Footer({required this.draft});

  final RecitationDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        SunbulaSpace.sm,
        18,
        MediaQuery.paddingOf(context).bottom + SunbulaSpace.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.recitationSave,
            expanded: true,
            tone: PrimaryButtonTone.night,
            onPressed: draft.canSave
                ? () =>
                      context.read<RecitationBloc>().add(const SaveRequested())
                : null,
          ),
          const SizedBox(height: SunbulaSpace.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.xl),
            child: Text(
              l10n.recitationSaveNote,
              textAlign: TextAlign.center,
              style: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
            ),
          ),
        ],
      ),
    );
  }
}
