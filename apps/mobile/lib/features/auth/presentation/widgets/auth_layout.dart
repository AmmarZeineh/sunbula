import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/arched_band.dart';
import '../../../../core/design/widgets/raised_by.dart';

/// The frame of the sign-in and invite screens: a centered header with an
/// arch [mark], a [brand] line and a [tagline]; the [form] in a white card
/// raised over the header's edge; and an optional [footer] under the card.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.mark,
    required this.brand,
    required this.tagline,
    required this.form,
    this.footer,
  });

  final IconData mark;
  final String brand;
  final String tagline;
  final Widget form;
  final Widget? footer;

  /// How far the form card rises over the header.
  static const double _overlap = 58;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    return Scaffold(
      // One Column, not a ListView: a list wraps each child in a repaint
      // boundary whose bounds would cut off taps on the raised part.
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthHeader(mark: mark, brand: brand, tagline: tagline),
            RaisedBy(
              overlap: _overlap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.gutter,
                ),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.circular(SunbulaRadius.form),
                    ),
                    boxShadow: SunbulaShadows.form,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    decoration: BoxDecoration(
                      color: SunbulaColors.surface,
                      borderRadius: BorderRadius.circular(SunbulaRadius.form),
                      border: Border.all(color: SunbulaColors.rule),
                    ),
                    child: form,
                  ),
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({
    required this.mark,
    required this.brand,
    required this.tagline,
  });

  final IconData mark;
  final String brand;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return ArchedBand(
      widthFactor: 2.8,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          26,
          MediaQuery.paddingOf(context).top + 34,
          26,
          92,
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 72,
              decoration: BoxDecoration(
                border: Border.all(color: SunbulaColors.gold, width: 1.5),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                  bottom: Radius.circular(18),
                ),
              ),
              child: Icon(mark, size: 30, color: SunbulaColors.gold),
            ),
            const SizedBox(height: SunbulaSpace.md),
            Semantics(
              header: true,
              child: Text(
                brand,
                style: SunbulaType.brand.copyWith(color: SunbulaColors.ivory),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: SunbulaSpace.xs),
            Text(
              tagline,
              style: SunbulaType.body.copyWith(color: SunbulaColors.goldPale),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
