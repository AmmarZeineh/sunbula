import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/paper_choices.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';
import '../domain/surah_status.dart';
import '../../recitation/presentation/sheet_chrome.dart';
import 'memorization_bloc.dart';
import 'paper_sheet.dart';
import 'record_refresh.dart';
import '../../../core/design/widgets/header_back_button.dart';
import 'widgets/hatch.dart';
import 'widgets/juz_arch.dart';

/// Changes to a student's paper sheet. Each completes with why it failed,
/// or null once saved.
final class PaperActions {
  const PaperActions({required this.add, required this.remove});

  final Future<RecordError?> Function(List<PaperPortion> portions) add;
  final Future<RecordError?> Function(String entryId) remove;
}

/// A student's memorization by juz (m-record.html "Memorization detail"): the
/// thirty arches, and under them the surahs of the juz tapped. With [paper],
/// the teacher or manager also adds what the student memorized before the
/// app ("إضافة محفوظ من الورقة") and withdraws it from a juz's card.
///
/// [record] must have progress; a new one (loaded again) replaces it on
/// screen. [bloc] is for tests.
class MemorizationScreen extends StatefulWidget {
  const MemorizationScreen({
    super.key,
    required this.record,
    required this.mushaf,
    this.paper,
    this.bloc,
  });

  final CurrentStudentRecord record;
  final MushafRepository mushaf;
  final PaperActions? paper;
  final MemorizationBloc? bloc;

  @override
  State<MemorizationScreen> createState() => _MemorizationScreenState();
}

class _MemorizationScreenState extends State<MemorizationScreen> {
  late final MemorizationBloc _bloc =
      widget.bloc ??
      MemorizationBloc(record: widget.record, mushaf: widget.mushaf);

  @override
  void didUpdateWidget(MemorizationScreen old) {
    super.didUpdateWidget(old);
    if (!identical(old.record, widget.record)) {
      _bloc.add(MemorizationRecordChanged(widget.record));
    }
  }

  @override
  void dispose() {
    if (widget.bloc == null) {
      _bloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _bloc,
    child: _MemorizationView(
      record: widget.record,
      mushaf: widget.mushaf,
      paper: widget.paper,
    ),
  );
}

class _MemorizationView extends StatelessWidget {
  const _MemorizationView({
    required this.record,
    required this.mushaf,
    required this.paper,
  });

  final CurrentStudentRecord record;
  final MushafRepository mushaf;
  final PaperActions? paper;

  Future<void> _add(
    BuildContext context,
    PaperActions paper,
    MemorizationState state,
  ) async {
    final portions = await PaperSheet.show(
      context,
      countedJuz: countedJuz(state.juz),
      countedSurahs: countedSurahs(record.progress!, record.paper),
      mushaf: mushaf,
    );
    if (portions == null || portions.isEmpty || !context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final error = await ArchVeil.run(
      context,
      paper.add(portions),
      l10n.accountSaving,
    );
    if (!context.mounted) {
      return;
    }
    if (error == null) {
      SunbulaSnackbar.show(
        context,
        title: l10n.paperAdded,
        tone: SnackbarTone.success,
      );
    } else {
      showRecordFailure(context, error);
    }
  }

  /// The arches per row, and the gap between them.
  static const int _columns = 6;
  static const double _gap = 7;

  Future<void> _remove(
    BuildContext context,
    PaperActions paper,
    PaperPortion entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final what = paperLabel(l10n, mushaf, entry);
    final confirmed = await showRecitationSheet<bool>(
      context,
      builder: (_) => _RemoveSheet(what: what),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final error = await ArchVeil.run(
      context,
      paper.remove(entry.entryId!),
      l10n.accountSaving,
    );
    if (!context.mounted) {
      return;
    }
    if (error == null) {
      SunbulaSnackbar.show(
        context,
        title: l10n.paperRemoved,
        tone: SnackbarTone.success,
      );
    } else {
      showRecordFailure(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = record.progress?.fullPages ?? 0;
    return Scaffold(
      body: BlocBuilder<MemorizationBloc, MemorizationState>(
        builder: (context, state) => SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArchedHeader(
                title: l10n.memorizationTitle,
                subtitle: l10n.memorizationSubtitle(
                  record.fullName,
                  formatInt(pages),
                ),
                trailing: HeaderBackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              SectionHeader(
                title: l10n.memorizationJuzTitle,
                trailing: l10n.memorizationJuzHint,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SunbulaSpace.gutter,
                  6,
                  SunbulaSpace.gutter,
                  0,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width =
                        (constraints.maxWidth - _gap * (_columns - 1)) /
                        _columns;
                    return Wrap(
                      spacing: _gap,
                      runSpacing: _gap,
                      children: [
                        for (final juz in state.juz)
                          SizedBox(
                            width: width,
                            child: JuzArch(
                              juz: juz,
                              selected: state.selected == juz.juz,
                              onTap: () => context.read<MemorizationBloc>().add(
                                JuzTapped(juz.juz),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (state.selectedJuz case final juz?)
                _JuzDetail(
                  juzNumber: juz.juz,
                  fullPages: juz.fullPages,
                  pageCount: juz.pageCount,
                  surahs: state.surahs,
                  mushaf: mushaf,
                  paperEntries: paper == null
                      ? const []
                      : paperEntriesOfJuz(
                          juz.juz,
                          juz.surahs(mushaf),
                          record.paper,
                        ),
                  onRemove: paper == null
                      ? null
                      : (entry) => _remove(context, paper!, entry),
                ),
              if (paper case final paper?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SunbulaSpace.gutter,
                    SunbulaSpace.lg,
                    SunbulaSpace.gutter,
                    0,
                  ),
                  child: PrimaryButton(
                    label: l10n.paperAdd,
                    tone: PrimaryButtonTone.night,
                    expanded: true,
                    onPressed: () => _add(context, paper, state),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card under the arches: the juz, its pages and its surahs with their
/// status.
class _JuzDetail extends StatelessWidget {
  const _JuzDetail({
    required this.juzNumber,
    required this.fullPages,
    required this.pageCount,
    required this.surahs,
    required this.mushaf,
    required this.paperEntries,
    required this.onRemove,
  });

  final int juzNumber;
  final int fullPages;
  final int pageCount;
  final List<SurahProgress> surahs;
  final MushafRepository mushaf;

  /// The paper entries of this juz that can be withdrawn, and how; none
  /// when the viewer cannot change the paper sheet.
  final List<PaperPortion> paperEntries;
  final ValueChanged<PaperPortion>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.gutter,
        14,
        SunbulaSpace.gutter,
        0,
      ),
      child: DecoratedBox(
        key: const ValueKey('juz-detail'),
        decoration: BoxDecoration(
          color: SunbulaColors.surface,
          borderRadius: BorderRadius.circular(SunbulaRadius.card),
          border: Border.all(color: SunbulaColors.rule),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      l10n.memorizationJuzHeading(formatInt(juzNumber)),
                      style: SunbulaType.cardTitle.copyWith(
                        fontSize: 16,
                        color: SunbulaColors.night,
                      ),
                    ),
                  ),
                  Text(
                    l10n.memorizationJuzPages(
                      formatInt(fullPages),
                      formatInt(pageCount),
                    ),
                    style: SunbulaType.caption.copyWith(
                      color: SunbulaColors.mute,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final (i, surah) in surahs.indexed) ...[
                if (i > 0) const Divider(),
                _SurahRow(
                  name: mushaf.surah(surah.surah).nameAr,
                  progress: surah,
                ),
              ],
              if (onRemove case final remove? when paperEntries.isNotEmpty) ...[
                const Divider(),
                const SizedBox(height: SunbulaSpace.xs),
                Text(
                  l10n.recordLegendPaper,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
                for (final entry in paperEntries)
                  _PaperEntryRow(
                    label: paperLabel(l10n, mushaf, entry),
                    onRemove: () => remove(entry),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.name, required this.progress});

  final String name;
  final SurahProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, background, ink) = switch (progress.status) {
      SurahStatus.full => (
        l10n.memorizationSurahFull,
        SunbulaColors.leaf,
        SunbulaColors.emerald,
      ),
      SurahStatus.repeat => (
        l10n.memorizationSurahRepeat,
        SunbulaMistakeColors.diacriticsSoft,
        SunbulaMistakeColors.diacritics,
      ),
      SurahStatus.partial => (
        l10n.memorizationSurahPartial,
        SunbulaMistakeColors.diacriticsSoft,
        SunbulaMistakeColors.diacritics,
      ),
      SurahStatus.none => (
        l10n.memorizationSurahNone,
        SunbulaColors.ivory,
        SunbulaColors.mute,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: SunbulaType.label.copyWith(color: SunbulaColors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (progress.fromPaper) ...[
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(3)),
              child: Hatch(width: 9, height: 9),
            ),
            const SizedBox(width: 5),
            Text(
              l10n.recordLegendPaper,
              style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
            ),
            const SizedBox(width: SunbulaSpace.sm),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(SunbulaRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              child: Text(
                label,
                style: SunbulaType.tab.copyWith(color: ink),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// How a paper entry is named: "الجزء ٢٧" or "سورة النبأ".
String paperLabel(
  AppLocalizations l10n,
  MushafRepository mushaf,
  PaperPortion entry,
) => switch (entry.kind) {
  PaperKind.juz => l10n.memorizationJuzHeading(formatInt(entry.number)),
  PaperKind.surah => l10n.paperSurah(mushaf.surah(entry.number).nameAr),
};

/// A paper entry in a juz's card, with "حذف".
class _PaperEntryRow extends StatelessWidget {
  const _PaperEntryRow({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(3)),
          child: Hatch(width: 9, height: 9),
        ),
        const SizedBox(width: SunbulaSpace.sm),
        Expanded(
          child: Text(
            label,
            style: SunbulaType.label.copyWith(color: SunbulaColors.ink),
          ),
        ),
        TextButton(
          onPressed: onRemove,
          style: TextButton.styleFrom(foregroundColor: SunbulaColors.rose),
          child: Text(
            l10n.paperRemove,
            semanticsLabel: '${l10n.paperRemove} $label',
            style: SunbulaType.label.copyWith(color: SunbulaColors.rose),
          ),
        ),
      ],
    );
  }
}

/// "حذف الجزء ٢٧ من الورقة؟": pops true to withdraw it.
class _RemoveSheet extends StatelessWidget {
  const _RemoveSheet({required this.what});

  final String what;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, SunbulaSpace.md, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetGrab(),
            Semantics(
              header: true,
              child: Text(
                l10n.paperRemoveTitle(what),
                textAlign: TextAlign.center,
                style: SunbulaType.cardTitle.copyWith(
                  color: SunbulaColors.night,
                ),
              ),
            ),
            const SizedBox(height: SunbulaSpace.xs),
            Text(
              l10n.paperRemoveBody,
              textAlign: TextAlign.center,
              style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
            ),
            const SizedBox(height: SunbulaSpace.lg),
            PrimaryButton(
              label: l10n.paperRemove,
              tone: PrimaryButtonTone.night,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: SunbulaSpace.sm),
            OutlineButton(
              label: l10n.paperKeep,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
