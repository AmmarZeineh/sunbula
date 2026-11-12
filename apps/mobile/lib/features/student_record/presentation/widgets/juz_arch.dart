import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/format/arabic_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/juz_progress.dart';
import '../../domain/student_record.dart';
import 'hatch.dart';

/// One juz as a small arch, filled as far as it is memorized: deep green when
/// whole, emerald from the bottom when partial, gold stripes when entered
/// from the paper sheet (`.jz div` in m-record.html). A gold ring marks the
/// [selected] one.
class JuzArch extends StatelessWidget {
  const JuzArch({
    super.key,
    required this.juz,
    required this.selected,
    required this.onTap,
  });

  static const double height = 44;

  final JuzProgress juz;
  final bool selected;
  final VoidCallback onTap;

  static const BorderRadius _shape = BorderRadius.only(
    topLeft: Radius.circular(16),
    topRight: Radius.circular(16),
    bottomLeft: Radius.circular(6),
    bottomRight: Radius.circular(6),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final full = juz.coverage == Coverage.full;
    final partial = juz.coverage == Coverage.partial;
    final onFill = full || partial;
    final border = juz.fromPaper
        ? SunbulaColors.gold
        : full
        ? SunbulaColors.night
        : SunbulaColors.rule;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.memorizationJuzHeading(formatInt(juz.juz)),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            // The mockup's ring: 2 pt of the ground, then 1.5 pt of gold.
            decoration: BoxDecoration(
              borderRadius: _shape,
              boxShadow: selected
                  ? const [
                      BoxShadow(color: SunbulaColors.ivory, spreadRadius: 2),
                      BoxShadow(color: SunbulaColors.gold, spreadRadius: 3.5),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: _shape,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SunbulaColors.surface,
                  borderRadius: _shape,
                  border: Border.all(color: border),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (juz.fromPaper)
                      const Hatch()
                    else if (full)
                      const ColoredBox(color: SunbulaColors.night)
                    else if (partial)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: juz.fullPages / juz.pageCount,
                          widthFactor: 1,
                          child: const ColoredBox(color: SunbulaColors.emerald),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          formatInt(juz.juz),
                          style: SunbulaType.label.copyWith(
                            fontWeight: FontWeight.w500,
                            color: juz.fromPaper
                                ? SunbulaColors.night
                                : onFill
                                ? SunbulaColors.surface
                                : SunbulaColors.mute,
                          ),
                          maxLines: 1,
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
