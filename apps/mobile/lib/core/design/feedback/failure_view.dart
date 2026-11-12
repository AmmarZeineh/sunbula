import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../errors/failure_kind.dart';
import '../icons.dart';
import '../tokens.dart';
import 'retry_under_veil.dart';

/// A screen whose data could not load (owner; option A of `m-noconn.html`):
/// centered in the page, the gold arch with a sign of what happened, a title,
/// one help line and "إعادة المحاولة", which runs the arch veil while
/// [onRetry] tries again.
///
/// Fill the space under the screen's header with it. A screen that already
/// has saved data shows that data with a `StaleDataBanner` instead.
class FailureView extends StatelessWidget {
  const FailureView({
    super.key,
    required this.kind,
    required this.onRetry,
    this.message,
    this.retryingLabel,
  });

  final FailureKind kind;

  /// Loads the screen again; the veil shows until it completes. Should it
  /// throw, the failure snackbar says why.
  final Future<void> Function() onRetry;

  /// The help line, such as "لم نتمكن من تحميل الحلقات…"; by default the
  /// generic one for [kind].
  final String? message;

  /// The veil's line while retrying; by default "جارٍ التحميل".
  final String? retryingLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = kind == FailureKind.connection;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(34, SunbulaSpace.xxl, 34, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FailureArt(
              icon: offline ? SunbulaIcons.noSignal : SunbulaIcons.alert,
            ),
            const SizedBox(height: 18),
            Text(
              offline
                  ? l10n.feedbackNoConnectionTitle
                  : l10n.feedbackLoadFailedTitle,
              style: SunbulaType.title.copyWith(
                fontSize: 21,
                color: SunbulaColors.night,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message ??
                  (offline
                      ? l10n.feedbackNoConnectionDetail
                      : l10n.error_UNKNOWN),
              style: SunbulaType.label.copyWith(
                color: SunbulaColors.mute,
                height: 1.85,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            _RetryButton(
              label: l10n.feedbackRetry,
              onPressed: () => retryUnderVeil(
                context,
                onRetry,
                retryingLabel ?? l10n.feedbackLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The gold arch of the failure, 96 × 108, with a dashed inner arch and
/// [icon] inside.
class _FailureArt extends StatelessWidget {
  const _FailureArt({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 108,
      child: CustomPaint(
        painter: const _ArchOutlinePainter(),
        child: Align(
          alignment: const Alignment(0, 0.12),
          child: Icon(icon, size: 38, color: SunbulaColors.night),
        ),
      ),
    );
  }
}

class _ArchOutlinePainter extends CustomPainter {
  const _ArchOutlinePainter();

  static RRect _arch(Rect rect, double top, double bottom) =>
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(top),
        topRight: Radius.circular(top),
        bottomLeft: Radius.circular(bottom),
        bottomRight: Radius.circular(bottom),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _arch(Offset.zero & size, 48, 22);
    // CSS radial-gradient(circle at 50% 60%, gold 10%, transparent 70%).
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.2),
          radius: 0.7,
          colors: [
            SunbulaColors.gold.withValues(alpha: 0.10),
            SunbulaColors.gold.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawRRect(
      outer.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = SunbulaColors.gold,
    );
    final inner = _arch((Offset.zero & size).deflate(7.5), 41, 16);
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = SunbulaColors.gold.withValues(alpha: 0.55);
    for (final metric in (Path()..addRRect(inner)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_ArchOutlinePainter oldDelegate) => false;
}

/// "إعادة المحاولة": deep green, with the gold retry arrows.
class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(SunbulaIcons.retry, size: 16, color: SunbulaColors.gold),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: SunbulaColors.night,
        foregroundColor: SunbulaColors.ivory,
        textStyle: SunbulaType.button.copyWith(fontSize: 13.5),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SunbulaRadius.field),
        ),
      ),
    );
  }
}
