import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record.dart';
import '../domain/surah_status.dart';
import 'memorization_bloc.dart';
import '../../../core/design/widgets/header_back_button.dart';
import 'widgets/hatch.dart';
import 'widgets/juz_arch.dart';

/// A student's memorization by juz (m-record.html "Memorization detail"): the
/// thirty arches, and under them the surahs of the juz tapped.
///
/// [record] must have progress. [bloc] is for tests.
class MemorizationScreen extends StatelessWidget {
  const MemorizationScreen({
    super.key,
    required this.record,
    required this.mushaf,
    this.bloc,
  });

  final CurrentStudentRecord record;
  final MushafRepository mushaf;
  final MemorizationBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _MemorizationView(record: record, mushaf: mushaf);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => MemorizationBloc(record: record, mushaf: mushaf),
      child: view,
    );
  }
}

class _MemorizationView extends StatelessWidget {
  const _MemorizationView({required this.record, required this.mushaf});

  final CurrentStudentRecord record;
  final MushafRepository mushaf;

  /// The arches per row, and the gap between them.
  static const int _columns = 6;
  static const double _gap = 7;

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
  });

  final int juzNumber;
  final int fullPages;
  final int pageCount;
  final List<SurahProgress> surahs;
  final MushafRepository mushaf;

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
