import 'package:flutter/material.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/surah.dart';
import '../../recitation/presentation/sheet_chrome.dart';
import '../../recitation/presentation/start_page_search.dart';
import '../domain/student_record.dart';

/// "إضافة محفوظ من الورقة" (m-record.html): what a student memorized before
/// the app, chosen by whole juz or whole surah. What is memorized already
/// shows dark and cannot be chosen. Pops the chosen portions, in mushaf
/// order, or nothing when dismissed.
class PaperSheet extends StatefulWidget {
  const PaperSheet({
    super.key,
    required this.countedJuz,
    required this.countedSurahs,
    required this.mushaf,
  });

  final Set<int> countedJuz;
  final Set<int> countedSurahs;
  final MushafRepository mushaf;

  /// Opens the sheet over [context].
  static Future<List<PaperPortion>?> show(
    BuildContext context, {
    required Set<int> countedJuz,
    required Set<int> countedSurahs,
    required MushafRepository mushaf,
  }) => showRecitationSheet<List<PaperPortion>>(
    context,
    builder: (_) => PaperSheet(
      countedJuz: countedJuz,
      countedSurahs: countedSurahs,
      mushaf: mushaf,
    ),
  );

  @override
  State<PaperSheet> createState() => _PaperSheetState();
}

class _PaperSheetState extends State<PaperSheet> {
  PaperKind _kind = PaperKind.juz;
  final Set<int> _juz = {};
  final Set<int> _surahs = {};
  final TextEditingController _query = TextEditingController();
  late final List<Surah> _allSurahs = [
    for (var n = 1; n <= 114; n++) widget.mushaf.surah(n),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Set<int> get _chosen => _kind == PaperKind.juz ? _juz : _surahs;

  void _toggle(int number) => setState(() {
    if (!_chosen.remove(number)) {
      _chosen.add(number);
    }
  });

  String _buttonLabel(AppLocalizations l10n) {
    final chosen = _chosen;
    if (chosen.isEmpty) {
      return l10n.paperPickFirst;
    }
    if (chosen.length == 1) {
      final only = chosen.single;
      return _kind == PaperKind.juz
          ? l10n.paperAddJuz(formatInt(only))
          : l10n.paperAddSurah(widget.mushaf.surah(only).nameAr);
    }
    final number = formatInt(chosen.length);
    return _kind == PaperKind.juz
        ? l10n.paperAddJuzMany(chosen.length, number)
        : l10n.paperAddSurahMany(chosen.length, number);
  }

  void _submit() {
    final numbers = _chosen.toList()..sort();
    Navigator.of(
      context,
    ).pop([for (final n in numbers) PaperPortion(_kind, n)]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.42;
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
                l10n.paperAdd,
                style: SunbulaType.cardTitle.copyWith(
                  fontSize: 19,
                  color: SunbulaColors.night,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              l10n.paperHint,
              style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
            ),
            const SizedBox(height: SunbulaSpace.md),
            _KindSwitch(
              kind: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: SunbulaSpace.md),
            if (_kind == PaperKind.juz)
              _JuzGrid(counted: widget.countedJuz, chosen: _juz, onTap: _toggle)
            else ...[
              SunbulaTextField(
                label: l10n.paperSurahSearch,
                controller: _query,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: SunbulaSpace.sm),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxListHeight),
                child: _SurahList(
                  surahs: matchSurahs(_allSurahs, _query.text),
                  counted: widget.countedSurahs,
                  chosen: _surahs,
                  onTap: _toggle,
                ),
              ),
            ],
            const SizedBox(height: SunbulaSpace.md),
            PrimaryButton(
              label: _buttonLabel(l10n),
              tone: PrimaryButtonTone.night,
              expanded: true,
              onPressed: _chosen.isEmpty ? null : _submit,
            ),
            const SizedBox(height: SunbulaSpace.sm),
            Text(
              l10n.paperRemoveLater,
              textAlign: TextAlign.center,
              style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
            ),
          ],
        ),
      ),
    );
  }
}

/// بالجزء / بالسورة.
class _KindSwitch extends StatelessWidget {
  const _KindSwitch({required this.kind, required this.onChanged});

  final PaperKind kind;
  final ValueChanged<PaperKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget segment(PaperKind value, String label) {
      final on = value == kind;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            key: ValueKey('paper-kind-${value.wireName}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: on ? SunbulaColors.night : null,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: SunbulaType.label.copyWith(
                  color: on ? SunbulaColors.goldPale : SunbulaColors.night,
                  fontWeight: on ? FontWeight.w500 : null,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.leaf,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            segment(PaperKind.juz, l10n.paperByJuz),
            segment(PaperKind.surah, l10n.paperBySurah),
          ],
        ),
      ),
    );
  }
}

/// The thirty juz, six to a row: chosen ones gold, counted ones dark.
class _JuzGrid extends StatelessWidget {
  const _JuzGrid({
    required this.counted,
    required this.chosen,
    required this.onTap,
  });

  static const int _columns = 6;
  static const double _gap = 6;

  final Set<int> counted;
  final Set<int> chosen;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (var juz = 1; juz <= 30; juz++)
              _Cell(
                key: ValueKey('paper-juz-$juz'),
                width: width,
                label: formatInt(juz),
                counted: counted.contains(juz),
                chosen: chosen.contains(juz),
                onTap: () => onTap(juz),
              ),
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.width,
    required this.label,
    required this.counted,
    required this.chosen,
    required this.onTap,
  });

  final double width;
  final String label;
  final bool counted;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border, ink) = counted
        ? (SunbulaColors.night, SunbulaColors.night, SunbulaColors.goldPale)
        : chosen
        ? (SunbulaColors.goldPale, SunbulaColors.gold, SunbulaColors.night)
        : (SunbulaColors.ivory, SunbulaColors.rule, SunbulaColors.ink);
    return Semantics(
      button: !counted,
      selected: chosen,
      enabled: !counted,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: counted ? null : onTap,
        child: Container(
          width: width,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: SunbulaType.label.copyWith(
              color: ink,
              fontWeight: chosen ? FontWeight.w600 : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The surahs matching the search, each one tapped to choose it; counted
/// ones say so and cannot be chosen.
class _SurahList extends StatelessWidget {
  const _SurahList({
    required this.surahs,
    required this.counted,
    required this.chosen,
    required this.onTap,
  });

  final List<Surah> surahs;
  final Set<int> counted;
  final Set<int> chosen;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (surahs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: SunbulaSpace.lg),
        child: Text(
          l10n.recitationNoMatches,
          textAlign: TextAlign.center,
          style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: surahs.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final surah = surahs[i];
        final isCounted = counted.contains(surah.number);
        final isChosen = chosen.contains(surah.number);
        return Semantics(
          button: !isCounted,
          selected: isChosen,
          enabled: !isCounted,
          child: InkWell(
            key: ValueKey('paper-surah-${surah.number}'),
            onTap: isCounted ? null : () => onTap(surah.number),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      formatInt(surah.number),
                      style: SunbulaType.caption.copyWith(
                        color: SunbulaColors.mute,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      surah.nameAr,
                      style: SunbulaType.label.copyWith(
                        color: isCounted
                            ? SunbulaColors.mute
                            : SunbulaColors.ink,
                      ),
                    ),
                  ),
                  if (isCounted)
                    Text(
                      l10n.memorizationSurahFull,
                      style: SunbulaType.caption.copyWith(
                        color: SunbulaColors.emerald,
                      ),
                    )
                  else if (isChosen)
                    const Icon(
                      SunbulaIcons.done,
                      size: 20,
                      color: SunbulaColors.gold,
                    )
                  else
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SunbulaColors.rule,
                          width: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
