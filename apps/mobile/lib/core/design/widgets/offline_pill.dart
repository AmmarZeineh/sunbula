import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../tokens.dart';

/// A gold-outlined pill for the header saying the work is saved on the phone.
///
/// Shown while the device is offline or [unsentCount] records wait to be
/// sent; hidden (zero size) when [online] and nothing is unsent.
class OfflinePill extends StatelessWidget {
  const OfflinePill({
    super.key,
    required this.unsentCount,
    required this.online,
  });

  final int unsentCount;
  final bool online;

  @override
  Widget build(BuildContext context) {
    if (online && unsentCount <= 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SunbulaRadius.pill),
          border: Border.all(color: SunbulaColors.gold.withValues(alpha: 0.55)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(11, 4, 12, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomPaint(
                size: Size.square(13),
                painter: _NoSignalIconPainter(),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  online ? l10n.offlinePillUnsent : l10n.offlinePillOffline,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.goldPale,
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

/// The mockups' crossed-out signal icon (a 24-unit line drawing), in gold.
class _NoSignalIconPainter extends CustomPainter {
  const _NoSignalIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 24;
    canvas.scale(unit);
    final path = Path()
      ..moveTo(3, 3)
      ..lineTo(21, 21)
      ..moveTo(9, 17)
      ..arcToPoint(const Offset(15, 17), radius: const Radius.circular(4))
      ..moveTo(5, 13)
      ..arcToPoint(const Offset(10, 10.3), radius: const Radius.circular(10))
      ..moveTo(14, 10.3)
      ..arcToPoint(const Offset(19, 13), radius: const Radius.circular(10));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = SunbulaColors.gold,
    );
  }

  @override
  bool shouldRepaint(_NoSignalIconPainter oldDelegate) => false;
}
