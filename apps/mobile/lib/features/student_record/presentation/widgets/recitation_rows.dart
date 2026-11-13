import 'package:flutter/material.dart';

import '../../../../core/design/icons.dart';
import '../../../../core/design/motion/entrance.dart';
import '../../../../core/design/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/student_record.dart';
import 'grade_label.dart';

/// One recitation in a list (`.it` in m-record.html): the range, a detail
/// line under it, the grade at the end and, while it is still on the phone,
/// a mark saying so. Without a [leading] the row starts at the range.
class RecitationRow extends StatelessWidget {
  const RecitationRow({
    super.key,
    required this.recitation,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final RecordedRecitation recitation;

  /// The range line.
  final String title;

  /// The line under it.
  final String detail;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: SunbulaType.name.copyWith(
                          color: SunbulaColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        detail,
                        style: SunbulaType.caption.copyWith(
                          color: SunbulaColors.mute,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SunbulaSpace.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GradeLabel(recitation.grade),
                    if (recitation.unsent)
                      Padding(
                        padding: const EdgeInsets.only(top: SunbulaSpace.xs),
                        child: _UnsentMark(l10n.recordUnsent),
                      ),
                  ],
                ),
                const SizedBox(width: SunbulaSpace.xs),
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

/// "بانتظار الإرسال": a small pill with a gold edge.
class _UnsentMark extends StatelessWidget {
  const _UnsentMark(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('unsent-mark'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SunbulaRadius.pill),
        border: Border.all(color: SunbulaColors.gold.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        child: Text(
          label,
          style: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
          maxLines: 1,
        ),
      ),
    );
  }
}

/// [rows] between hairlines, in the screen's side margins. Under an
/// `EntranceScope` the first of them arrive one after the other.
class RecitationRows extends StatelessWidget {
  const RecitationRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            EntranceItem(index: i, child: rows[i]),
          ],
        ],
      ),
    );
  }
}
