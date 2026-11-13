import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/presentation/renderer/mistake_colors.dart';
import 'recitation_labels.dart';

/// The sheet that opens when the teacher taps a word: the word large, where
/// it is, the six mistake types (the word's current one lit) and, for a
/// marked word, "إلغاء التعليم". Choosing closes it.
class MistakeSheet extends StatelessWidget {
  const MistakeSheet({
    super.key,
    required this.wordText,
    required this.where,
    required this.current,
    required this.onChosen,
    required this.onRemoved,
  });

  /// The word in the Uthmanic script.
  final String wordText;

  /// "النبإ، الآية ٦".
  final String where;

  /// The word's mark, or null for a word not marked.
  final MistakeType? current;

  final ValueChanged<MistakeType> onChosen;

  /// Null for a word that is not marked (nothing to remove).
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remove = onRemoved;
    void choose(MistakeType type) {
      Navigator.of(context).pop();
      onChosen(type);
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, SunbulaSpace.md, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetGrab(),
            Text(
              wordText,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              textScaler: TextScaler.noScaling,
              style: SunbulaType.mushaf(
                SunbulaType.uthmanicHafs,
                28,
                SunbulaColors.ink,
              ).copyWith(height: 1.7),
            ),
            Text(
              where,
              textAlign: TextAlign.center,
              style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < MistakeType.values.length; i += 2) ...[
              if (i > 0) const SizedBox(height: SunbulaSpace.sm),
              Row(
                children: [
                  for (var j = i; j < i + 2; j++) ...[
                    if (j > i) const SizedBox(width: SunbulaSpace.sm),
                    Expanded(
                      child: _TypeChip(
                        type: MistakeType.values[j],
                        label: mistakeLabel(l10n, MistakeType.values[j]),
                        selected: current == MistakeType.values[j],
                        onTap: () => choose(MistakeType.values[j]),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (remove != null) ...[
              const SizedBox(height: SunbulaSpace.sm),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  remove();
                },
                borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Center(
                    child: Text(
                      l10n.recitationRemoveMark,
                      style: SunbulaType.label.copyWith(
                        color: SunbulaColors.mute,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One mistake type: a colored dot and its name, lit when [selected].
class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final MistakeType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = mistakeInk(type);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: ValueKey('mistake-${type.code}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? mistakeTint(type) : null,
            borderRadius: BorderRadius.circular(SunbulaRadius.button),
            border: Border.all(color: selected ? ink : SunbulaColors.rule),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 10, height: 10),
                  ),
                  const SizedBox(width: SunbulaSpace.sm),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SunbulaType.body.copyWith(
                        color: selected ? ink : SunbulaColors.ink,
                        fontWeight: selected
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
