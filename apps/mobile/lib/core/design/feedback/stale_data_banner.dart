import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets/outline_button.dart';
import 'retry_under_veil.dart';

/// Over cached content that could not be refreshed (owner; option C of
/// `m-noconn.html`): a compact card with a rose leading edge, "لا يوجد
/// اتصال بالإنترنت", "تعرض آخر بيانات محفوظة" and "تحديث", which runs the
/// arch veil while [onRefresh] tries again. The saved data stays on screen.
///
/// Raise it over the header like a lifted card (`RaisedBy`), and put a
/// [LastUpdatedLine] below the content.
class StaleDataBanner extends StatelessWidget {
  const StaleDataBanner({
    super.key,
    required this.onRefresh,
    this.refreshingLabel,
  });

  /// Loads the data again; the veil shows until it completes. Should it
  /// throw, the failure snackbar says why.
  final Future<void> Function() onRefresh;

  /// The veil's line while refreshing; by default "جارٍ التحميل".
  final String? refreshingLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(boxShadow: SunbulaShadows.lifted),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SunbulaColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SunbulaColors.rule),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ColoredBox(
                color: SunbulaColors.rose,
                child: SizedBox(width: 4),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(9, 11, 13, 11),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: SunbulaColors.roseTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          SunbulaIcons.noSignal,
                          size: 17,
                          color: SunbulaColors.rose,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.feedbackNoConnectionTitle,
                                style: SunbulaType.body.copyWith(
                                  color: SunbulaColors.ink,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                l10n.feedbackStaleDetail,
                                style: SunbulaType.caption.copyWith(
                                  color: SunbulaColors.mute,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlineButton.compact(
                        label: l10n.feedbackRefresh,
                        onPressed: () => retryUnderVeil(
                          context,
                          onRefresh,
                          refreshingLabel ?? l10n.feedbackLoading,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "آخر تحديث: …" under cached content, with [when] already formatted, such
/// as "اليوم ٨:١٥ صباحًا".
class LastUpdatedLine extends StatelessWidget {
  const LastUpdatedLine(this.when, {super.key});

  final String when;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        AppLocalizations.of(context).feedbackLastUpdated(when),
        style: SunbulaType.caption.copyWith(
          fontSize: 11,
          color: SunbulaColors.mute,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
