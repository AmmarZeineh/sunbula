import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_band.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../core/errors/failure_kind.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/class_session.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_page.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import '../../mushaf/presentation/mushaf_page_view.dart';
import '../../mushaf/presentation/renderer/mistake_colors.dart';
import '../../mushaf/presentation/renderer/mushaf_page_renderer.dart';
import '../domain/recitation_repository.dart';
import 'discard_sheet.dart';
import 'mistake_sheet.dart';
import 'recitation_bloc.dart';
import 'recitation_labels.dart';
import 'recitation_summary_sheet.dart';
import 'start_page_sheet.dart';

/// Recording one student's recitation, full screen above the shell: the
/// teacher picks the page to start on, taps the words that are wrong, turns
/// pages and finishes in the summary. Pops back to the class once the
/// recitation is saved (or the teacher leaves it).
///
/// [bloc] and [renderer] are for tests; the app builds its own.
class RecitationScreen extends StatefulWidget {
  const RecitationScreen({
    super.key,
    required this.student,
    this.bloc,
    this.renderer,
  });

  final SessionStudent student;

  /// A bloc to use instead of building one from the service locator. The
  /// caller closes it.
  final RecitationBloc? bloc;

  final MushafPageRenderer? renderer;

  @override
  State<RecitationScreen> createState() => _RecitationScreenState();
}

class _RecitationScreenState extends State<RecitationScreen> {
  late Future<MushafRepository> _mushaf = _loadMushaf();

  Future<MushafRepository> _loadMushaf() async {
    try {
      return await sl.getAsync<MushafRepository>();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'recitation',
          context: ErrorDescription('while loading the mushaf'),
        ),
      );
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final given = widget.bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: _view());
    }
    return FutureBuilder<MushafRepository>(
      future: _mushaf,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Column(
              children: [
                _Header(
                  name: widget.student.fullName,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: FailureView(
                    kind: FailureKind.server,
                    onRetry: () async {
                      setState(() => _mushaf = _loadMushaf());
                    },
                  ),
                ),
              ],
            ),
          );
        }
        final mushaf = snapshot.data;
        if (mushaf == null) {
          return Scaffold(
            body: Column(
              children: [
                _Header(
                  name: widget.student.fullName,
                  onClose: () => Navigator.of(context).pop(),
                ),
                const Expanded(child: _PageShimmer()),
              ],
            ),
          );
        }
        return BlocProvider(
          create: (_) => RecitationBloc(
            repository: sl<RecitationRepository>(),
            mushaf: mushaf,
            studentId: widget.student.id,
          ),
          child: _view(),
        );
      },
    );
  }

  Widget _view() => _RecitationView(
    student: widget.student,
    renderer: widget.renderer ?? sl<MushafPageRenderer>(),
  );
}

class _RecitationView extends StatefulWidget {
  const _RecitationView({required this.student, required this.renderer});

  final SessionStudent student;
  final MushafPageRenderer renderer;

  @override
  State<_RecitationView> createState() => _RecitationViewState();
}

class _RecitationViewState extends State<_RecitationView> {
  @override
  void initState() {
    super.initState();
    // The picker opens as soon as the screen does; the app never suggests a
    // page.
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickStartPage());
  }

  Future<void> _pickStartPage() async {
    if (!mounted) {
      return;
    }
    final bloc = context.read<RecitationBloc>();
    if (bloc.state is! RecitationPicking) {
      return;
    }
    final page = await showSunbulaSheet<int>(
      context,
      builder: (_) => StartPageSheet(mushaf: bloc.mushaf),
    );
    if (!mounted) {
      return;
    }
    if (page == null) {
      // Dismissed without a choice: nothing to record.
      Navigator.of(context).pop();
      return;
    }
    bloc.add(StartPageChosen(page));
  }

  /// Leaves the recitation, after asking when there is something to lose.
  Future<void> _leave() async {
    final state = context.read<RecitationBloc>().state;
    if (state is RecitationInProgress && state.draft.hasProgress) {
      final discard = await showSunbulaSheet<bool>(
        context,
        builder: (_) => const DiscardSheet(),
      );
      if (discard != true || !mounted) {
        return;
      }
    }
    Navigator.of(context).pop();
  }

  void _openMistakeSheet(WordRef word) {
    final bloc = context.read<RecitationBloc>();
    final state = bloc.state;
    final page = state is RecitationInProgress ? state.page : null;
    if (state is! RecitationInProgress || page == null || state.saving) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final current = state.draft.marks[word];
    showSunbulaSheet<void>(
      context,
      builder: (_) => MistakeSheet(
        wordText: _textOf(page, word),
        where: l10n.recitationWordWhere(
          bloc.mushaf.surah(word.surah).nameAr,
          formatInt(word.ayah),
        ),
        current: current,
        onChosen: (type) => bloc.add(WordMarked(word, type)),
        onRemoved: current == null ? null : () => bloc.add(MarkRemoved(word)),
      ),
    );
  }

  static String _textOf(MushafPage page, WordRef ref) {
    for (final line in page.lines) {
      for (final word in line.words) {
        if (word.ref == ref) {
          return word.text;
        }
      }
    }
    return '';
  }

  Future<void> _openSummary() async {
    final bloc = context.read<RecitationBloc>();
    final saved = await openOnce(
      context,
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        backgroundColor: SunbulaColors.ivory,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: RecitationSummarySheet(studentName: widget.student.fullName),
        ),
      ),
    );
    if (saved == true && mounted) {
      SunbulaSnackbar.show(
        context,
        title: AppLocalizations.of(context).recitationSaved,
        tone: SnackbarTone.success,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecitationBloc>();
    return BlocBuilder<RecitationBloc, RecitationState>(
      builder: (context, state) {
        final progress = state is RecitationInProgress ? state : null;
        return PopScope(
          canPop: progress == null || !progress.draft.hasProgress,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _leave();
            }
          },
          child: Scaffold(
            body: Column(
              children: [
                _Header(
                  name: widget.student.fullName,
                  onClose: _leave,
                  counts: progress == null
                      ? null
                      : _Counts(
                          state: progress,
                          onTogglePrevious: () =>
                              bloc.add(const PreviousToggled()),
                        ),
                ),
                Expanded(
                  child: progress == null
                      ? const SizedBox.shrink()
                      : _PageArea(
                          state: progress,
                          mushaf: bloc.mushaf,
                          renderer: widget.renderer,
                          onWordTap: _openMistakeSheet,
                          onRetry: () async {
                            bloc.add(const PageRetryRequested());
                            await bloc.stream.firstWhere(
                              (s) =>
                                  s is! RecitationInProgress ||
                                  s.page != null ||
                                  s.pageFailed,
                              orElse: () => bloc.state,
                            );
                          },
                        ),
                ),
                if (progress != null &&
                    progress.page != null &&
                    progress.showPrevious &&
                    progress.previous.isNotEmpty)
                  const _PreviousLegend(),
                if (progress != null)
                  _Buttons(
                    onNext: progress.page != null && progress.draft.canTurnPage
                        ? () => bloc.add(const NextPageRequested())
                        : null,
                    onFinish: _openSummary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The slim arched header (`.rhdr`): the student's name, "يسمّع الآن", ✕ and
/// under them [counts].
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.onClose, this.counts});

  final String name;
  final VoidCallback onClose;
  final Widget? counts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = this.counts;
    return ArchedBand(
      widthFactor: 2.6,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 10,
          20,
          26,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SunbulaType.cardTitle.copyWith(
                            fontSize: 19,
                            color: SunbulaColors.ivory,
                          ),
                        ),
                      ),
                      Text(
                        l10n.recitationNow,
                        style: SunbulaType.small.copyWith(
                          color: SunbulaColors.ivory.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SunbulaSpace.md),
                Semantics(
                  button: true,
                  label: l10n.feedbackClose,
                  excludeSemantics: true,
                  child: InkWell(
                    key: const ValueKey('recitation-close'),
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: SunbulaColors.goldPale.withValues(
                                alpha: 0.35,
                              ),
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
                ),
              ],
            ),
            ?counts,
          ],
        ),
      ),
    );
  }
}

/// One chip per mistake type marked so far, and the chip that shows or hides
/// last time's mistakes when the page on screen has some.
class _Counts extends StatelessWidget {
  const _Counts({required this.state, required this.onTogglePrevious});

  final RecitationInProgress state;
  final VoidCallback onTogglePrevious;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byType = <MistakeType, int>{};
    for (final type in state.draft.marks.values) {
      byType[type] = (byType[type] ?? 0) + 1;
    }
    final hasPrevious = state.previous.isNotEmpty;
    if (byType.isEmpty && !hasPrevious) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: SunbulaSpace.sm),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final type in MistakeType.values)
            if (byType[type] case final count?)
              _Chip(
                dot: mistakeTint(type),
                label: l10n.recitationTypeCount(
                  mistakeLabel(l10n, type),
                  formatInt(count),
                ),
              ),
          if (hasPrevious)
            _Chip(
              key: const ValueKey('previous-chip'),
              label: l10n.recitationPreviousChip,
              on: state.showPrevious,
              onTap: onTogglePrevious,
            ),
        ],
      ),
    );
  }
}

/// A pill of the header's counts row; with [onTap] it is a toggle, lit while
/// [on].
class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    this.dot,
    this.on = true,
    this.onTap,
  });

  final String label;
  final Color? dot;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dot = this.dot;
    final toggle = onTap != null;
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.ivory.withValues(alpha: on ? 0.16 : 0.06),
        borderRadius: BorderRadius.circular(SunbulaRadius.pill),
        border: toggle
            ? Border.all(
                color: SunbulaColors.goldPale.withValues(alpha: on ? 0.7 : 0.3),
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: toggle ? 6 : 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              DecoratedBox(
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                child: const SizedBox(width: 7, height: 7),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: SunbulaType.tab.copyWith(
                color: SunbulaColors.ivory.withValues(alpha: on ? 1 : 0.7),
              ),
            ),
          ],
        ),
      ),
    );
    if (!toggle) {
      return pill;
    }
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(widthFactor: 1, heightFactor: 1, child: pill),
        ),
      ),
    );
  }
}

/// The middle of the screen: the page, its placeholder while it loads, or the
/// failure with its retry.
class _PageArea extends StatelessWidget {
  const _PageArea({
    required this.state,
    required this.mushaf,
    required this.renderer,
    required this.onWordTap,
    required this.onRetry,
  });

  final RecitationInProgress state;
  final MushafRepository mushaf;
  final MushafPageRenderer renderer;
  final ValueChanged<WordRef> onWordTap;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final page = state.page;
    if (page != null) {
      return MushafPageView(
        page: page,
        mushaf: mushaf,
        renderer: renderer,
        marks: {
          for (final MapEntry(key: word, value: type)
              in state.draft.marks.entries)
            word: MistakeMark(type),
        },
        previous: state.showPrevious ? state.previous.keys.toSet() : const {},
        onWordTap: onWordTap,
      );
    }
    if (state.pageFailed) {
      return FailureView(kind: FailureKind.server, onRetry: onRetry);
    }
    return const _PageShimmer();
  }
}

class _PageShimmer extends StatelessWidget {
  const _PageShimmer();

  @override
  Widget build(BuildContext context) => const Shimmer(
    child: Padding(
      padding: EdgeInsets.fromLTRB(14, 40, 14, SunbulaSpace.md),
      child: ShimmerBlock(height: 360, radius: 8),
    ),
  );
}

/// The dashed key under the page: what the dashed underline means.
class _PreviousLegend extends StatelessWidget {
  const _PreviousLegend();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
    child: Row(
      children: [
        const CustomPaint(size: Size(22, 2), painter: _DashPainter()),
        const SizedBox(width: SunbulaSpace.sm),
        Expanded(
          child: Text(
            AppLocalizations.of(context).recitationPreviousLegend,
            style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
          ),
        ),
      ],
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SunbulaColors.mute
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + 3, size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// "الصفحة التالية" and "إنهاء التسميع" (`.rbtns`).
class _Buttons extends StatelessWidget {
  const _Buttons({required this.onNext, required this.onFinish});

  final VoidCallback? onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        SunbulaSpace.md,
        16,
        MediaQuery.paddingOf(context).bottom + SunbulaSpace.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlineButton(
              label: l10n.recitationNextPage,
              expanded: true,
              onPressed: onNext,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PrimaryButton(
              label: l10n.recitationFinish,
              expanded: true,
              tone: PrimaryButtonTone.night,
              onPressed: onFinish,
            ),
          ),
        ],
      ),
    );
  }
}
