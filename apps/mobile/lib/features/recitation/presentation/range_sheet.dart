import 'package:flutter/material.dart';

import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/ayah_ref.dart';
import '../../mushaf/domain/mushaf_repository.dart';

/// The sheet that sets the recited range: a "من" and an "إلى" row, each a
/// surah and an ayah (bounded by the surah's length). It pops with the new
/// range on "تم", which is off while the first ayah comes after the last.
class RangeSheet extends StatefulWidget {
  const RangeSheet({super.key, required this.mushaf, required this.initial});

  final MushafRepository mushaf;
  final AyahRange initial;

  @override
  State<RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<RangeSheet> {
  late AyahRef _from = widget.initial.from;
  late AyahRef _to = widget.initial.to;

  bool get _valid => _from <= _to;

  /// [ref] moved to [surah], with its ayah kept within the surah.
  AyahRef _inSurah(AyahRef ref, int surah) =>
      AyahRef(surah, ref.ayah.clamp(1, widget.mushaf.surah(surah).ayahCount));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, SunbulaSpace.md, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetGrab(),
            Semantics(
              header: true,
              child: Text(
                l10n.recitationRangeSheetTitle,
                style: SunbulaType.cardTitle.copyWith(
                  color: SunbulaColors.night,
                ),
              ),
            ),
            const SizedBox(height: SunbulaSpace.md),
            _Endpoint(
              key: const ValueKey('range-from'),
              label: l10n.recitationRangeFrom,
              mushaf: widget.mushaf,
              ref: _from,
              onChanged: (ref) => setState(() => _from = ref),
              inSurah: _inSurah,
            ),
            const SizedBox(height: SunbulaSpace.sm),
            _Endpoint(
              key: const ValueKey('range-to'),
              label: l10n.recitationRangeTo,
              mushaf: widget.mushaf,
              ref: _to,
              onChanged: (ref) => setState(() => _to = ref),
              inSurah: _inSurah,
            ),
            if (!_valid) FieldErrorMessage(l10n.recitationRangeInvalid),
            const SizedBox(height: SunbulaSpace.lg),
            PrimaryButton(
              label: l10n.summaryDone,
              expanded: true,
              onPressed: _valid
                  ? () => Navigator.of(context).pop(AyahRange(_from, _to))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// One end of the range: its label, the ayah stepper, and the surah picker.
class _Endpoint extends StatelessWidget {
  const _Endpoint({
    super.key,
    required this.label,
    required this.mushaf,
    required this.ref,
    required this.onChanged,
    required this.inSurah,
  });

  final String label;
  final MushafRepository mushaf;
  final AyahRef ref;
  final ValueChanged<AyahRef> onChanged;
  final AyahRef Function(AyahRef ref, int surah) inSurah;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = mushaf.surah(ref.surah).ayahCount;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
        border: Border.all(color: SunbulaColors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SunbulaSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: SunbulaType.labelStrong.copyWith(
                      color: SunbulaColors.night,
                    ),
                  ),
                ),
                // Minus on the left and plus on the right, as numbers read.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      _StepButton(
                        key: ValueKey('$label-less'),
                        glyph: '−',
                        semanticLabel: '$label، ${l10n.recitationAyahPrevious}',
                        onTap: ref.ayah > 1
                            ? () => onChanged(AyahRef(ref.surah, ref.ayah - 1))
                            : null,
                      ),
                      SizedBox(
                        width: 44,
                        child: Semantics(
                          label: '$label ${formatInt(ref.ayah)}',
                          excludeSemantics: true,
                          child: Text(
                            formatInt(ref.ayah),
                            textAlign: TextAlign.center,
                            style: SunbulaType.number.copyWith(
                              color: SunbulaColors.night,
                            ),
                          ),
                        ),
                      ),
                      _StepButton(
                        key: ValueKey('$label-more'),
                        glyph: '+',
                        semanticLabel: '$label، ${l10n.recitationAyahNext}',
                        onTap: ref.ayah < count
                            ? () => onChanged(AyahRef(ref.surah, ref.ayah + 1))
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SunbulaSpace.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: SunbulaColors.ivory,
                borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                border: Border.all(color: SunbulaColors.rule),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Semantics(
                  label: label,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      key: ValueKey('$label-surah'),
                      value: ref.surah,
                      isExpanded: true,
                      menuMaxHeight: 320,
                      dropdownColor: SunbulaColors.surface,
                      style: SunbulaType.input.copyWith(
                        color: SunbulaColors.ink,
                      ),
                      items: [
                        for (var n = 1; n <= 114; n++)
                          DropdownMenuItem(
                            value: n,
                            child: Text(
                              '${formatInt(n)}. ${mushaf.surah(n).nameAr}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (surah) {
                        if (surah != null) {
                          onChanged(inSurah(ref, surah));
                        }
                      },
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

/// A round-cornered − or + of the stepper; dimmed and inert when [onTap] is
/// null.
class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    required this.onTap,
  });

  final String glyph;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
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
                color: enabled ? SunbulaColors.leaf : null,
                borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                border: Border.all(
                  color: enabled ? SunbulaColors.leaf : SunbulaColors.rule,
                ),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Text(
                    glyph,
                    style: SunbulaType.title.copyWith(
                      color: enabled ? SunbulaColors.night : SunbulaColors.hint,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
