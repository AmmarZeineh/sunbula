import 'package:flutter/material.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/surah.dart';
import 'start_page_search.dart';

/// "من أين يبدأ؟": the sheet where the teacher picks the page to start on,
/// by searching the 114 surahs or typing a page number. It pops with the
/// page (and with nothing when dismissed). The app never suggests a page.
class StartPageSheet extends StatefulWidget {
  const StartPageSheet({super.key, required this.mushaf});

  final MushafRepository mushaf;

  @override
  State<StartPageSheet> createState() => _StartPageSheetState();
}

class _StartPageSheetState extends State<StartPageSheet> {
  final TextEditingController _query = TextEditingController();
  late final List<Surah> _surahs = [
    for (var n = 1; n <= 114; n++) widget.mushaf.surah(n),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = pageNumberOf(_query.text);
    final surahs = page != null
        ? const <Surah>[]
        : matchSurahs(_surahs, _query.text);
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SunbulaSpace.xl,
            SunbulaSpace.md,
            SunbulaSpace.xl,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetGrab(),
              Semantics(
                header: true,
                child: Text(
                  l10n.recitationStartTitle,
                  style: SunbulaType.cardTitle.copyWith(
                    color: SunbulaColors.night,
                  ),
                ),
              ),
              const SizedBox(height: SunbulaSpace.md),
              SunbulaTextField(
                label: l10n.recitationSearchLabel,
                controller: _query,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: SunbulaSpace.sm),
              Expanded(
                child: page == null && surahs.isEmpty
                    ? Center(
                        child: Text(
                          l10n.recitationNoMatches,
                          style: SunbulaType.label.copyWith(
                            color: SunbulaColors.mute,
                          ),
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          if (page != null)
                            _Row(
                              key: const ValueKey('start-page'),
                              leading: const Icon(
                                SunbulaIcons.recitations,
                                size: 20,
                                color: SunbulaColors.night,
                              ),
                              title: l10n.mushafPageNumber(formatInt(page)),
                              onTap: () => Navigator.of(context).pop(page),
                            ),
                          for (final surah in surahs)
                            _Row(
                              key: ValueKey('start-surah-${surah.number}'),
                              leading: Text(
                                formatInt(surah.number),
                                style: SunbulaType.monogram.copyWith(
                                  color: SunbulaColors.night,
                                ),
                              ),
                              title: surah.nameAr,
                              trailing: l10n.recitationSurahStartPage(
                                formatInt(surah.startPage),
                              ),
                              onTap: () =>
                                  Navigator.of(context).pop(surah.startPage),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One choice of the sheet: a tile, a title and perhaps the page it opens.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.leading,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SunbulaColors.leaf,
                  borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                ),
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Center(child: leading),
                ),
              ),
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: Text(
                  title,
                  style: SunbulaType.name.copyWith(color: SunbulaColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: SunbulaSpace.sm),
                Text(
                  trailing,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                  maxLines: 1,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
