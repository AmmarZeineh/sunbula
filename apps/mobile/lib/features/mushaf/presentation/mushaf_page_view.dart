import 'package:flutter/widgets.dart';

import '../../../core/design/tokens.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/mistake_mark.dart';
import '../domain/mushaf_line.dart';
import '../domain/mushaf_page.dart';
import '../domain/mushaf_repository.dart';
import '../domain/word_ref.dart';
import 'renderer/mushaf_page_renderer.dart';

/// The basmallah as the Quran text spells it (the words of page 1, line 2).
const String _basmallah = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

/// Width over height of the printed Madani page's text block.
const double pageAspectRatio = 0.62;

/// One mushaf page as the approved mockup draws it: a header with the
/// page's first surah and the page number, over a gold double frame that the
/// [renderer] fills with the page's lines.
///
/// It takes the size its parent gives it; the parent must bound both
/// dimensions. Inside that box it centers a frame shaped like the printed
/// page ([pageAspectRatio]), so on a wide or short box (tablet, landscape) the
/// frame stays page-shaped instead of stretching and spreading justified lines
/// into wide word gaps.
class MushafPageView extends StatelessWidget {
  const MushafPageView({
    super.key,
    required this.page,
    required this.mushaf,
    required this.renderer,
    this.marks = const {},
    this.previous = const {},
    this.onWordTap,
  });

  final MushafPage page;
  final MushafRepository mushaf;
  final MushafPageRenderer renderer;
  final Map<WordRef, MistakeMark> marks;

  /// Last time's mistakes on this page, drawn faintly.
  final Set<WordRef> previous;
  final ValueChanged<WordRef>? onWordTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstSurah = mushaf.surah(
      mushaf.ayahsOnPage(page.number).first.surah,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.mushafSurahName(firstSurah.nameAr),
                style: SunbulaType.caption.copyWith(
                  color: SunbulaColors.night,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                l10n.mushafPageNumber(formatInt(page.number)),
                style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: AspectRatio(
                aspectRatio: pageAspectRatio,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: SunbulaColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SunbulaColors.gold, width: 1.5),
                  ),
                  child: Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      10,
                      8,
                      10,
                      10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: SunbulaColors.goldPale),
                    ),
                    child: Builder(
                      builder: (context) => renderer.build(
                        context,
                        page,
                        marks: marks,
                        previous: previous,
                        onWordTap: onWordTap,
                        otherLine: (line) => _otherLine(context, line),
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

  Widget _otherLine(BuildContext context, MushafLine line) {
    return switch (line.type) {
      MushafLineType.surahName => _SurahNameLine(
        name: mushaf.surah(line.surah!).nameAr,
      ),
      MushafLineType.basmallah => const _BasmallahLine(),
      MushafLineType.ayah => const SizedBox.shrink(),
    };
  }
}

/// A line's text sized to its slot, never scaled by the system text scale.
class _SlotText extends StatelessWidget {
  const _SlotText({
    required this.text,
    required this.color,
    required this.slot,
  });

  final String text;
  final Color color;
  final double slot;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      softWrap: false,
      style: SunbulaType.mushaf(SunbulaType.uthmanicHafs, slot * 0.6, color),
    ),
  );
}

/// A surah's name between two ayahs: a leaf pill with a pale gold edge.
class _SurahNameLine extends StatelessWidget {
  const _SurahNameLine({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final slot = constraints.maxHeight;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: slot * 0.1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: SunbulaColors.leaf,
            border: Border.all(color: SunbulaColors.goldPale),
            borderRadius: BorderRadius.circular(SunbulaRadius.pill),
          ),
          child: Center(
            child: _SlotText(
              text: AppLocalizations.of(context).mushafSurahName(name),
              color: SunbulaColors.night,
              slot: slot,
            ),
          ),
        ),
      );
    },
  );
}

class _BasmallahLine extends StatelessWidget {
  const _BasmallahLine();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Center(
      child: _SlotText(
        text: _basmallah,
        color: SunbulaColors.ink,
        slot: constraints.maxHeight,
      ),
    ),
  );
}
