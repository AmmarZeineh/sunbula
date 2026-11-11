import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// The class days of a circle (m-manager1.html, "Add a circle"): seven
/// chips from Saturday, as the week runs in Syria. Days are 0 = Sunday to
/// 6 = Saturday.
class DayPicker extends StatelessWidget {
  const DayPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.error = false,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  /// Outlines the chips in rose, as a field at fault.
  final bool error;

  static const List<int> _week = [6, 0, 1, 2, 3, 4, 5];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final day in _week)
          _DayChip(
            label: l10n.circleDayShort('$day'),
            fullName: l10n.weekdayName('$day'),
            selected: selected.contains(day),
            error: error,
            onTap: () => onChanged(
              selected.contains(day)
                  ? ({...selected}..remove(day))
                  : {...selected, day},
            ),
          ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.fullName,
    required this.selected,
    required this.error,
    required this.onTap,
  });

  final String label;
  final String fullName;
  final bool selected;
  final bool error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: fullName,
      excludeSemantics: true,
      child: Material(
        color: selected ? SunbulaColors.emerald : SunbulaColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SunbulaRadius.chip),
          side: BorderSide(
            color: selected
                ? SunbulaColors.emerald
                : error
                ? SunbulaColors.rose
                : SunbulaColors.rule,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: SunbulaType.label.copyWith(
                    color: selected ? SunbulaColors.surface : SunbulaColors.ink,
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
