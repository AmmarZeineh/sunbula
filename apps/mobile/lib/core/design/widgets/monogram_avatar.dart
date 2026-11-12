import 'package:flutter/material.dart';

import '../tokens.dart';

/// The first two letters of the first word of [name], keeping each letter's
/// diacritics, or an empty string for a blank name.
String monogramOf(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  return words.first.characters.take(2).toString();
}

/// A person's (or circle's) initials in a rounded square.
///
/// [emphasized] draws pale gold on deep green, for the person who matters
/// most on the screen; otherwise deep green on the leaf tint. [large] is the
/// 44 pt size used in lifted cards; the default 38 pt suits list rows.
///
/// It is decorative: the name it stands for is always shown beside it.
class MonogramAvatar extends StatelessWidget {
  const MonogramAvatar(
    this.name, {
    super.key,
    this.emphasized = false,
    this.large = false,
  });

  final String name;
  final bool emphasized;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final side = large ? 44.0 : 38.0;
    final style = large ? SunbulaType.monogramLarge : SunbulaType.monogram;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: side,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: emphasized ? SunbulaColors.night : SunbulaColors.leaf,
            borderRadius: BorderRadius.circular(
              large ? SunbulaRadius.button : SunbulaRadius.tile,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SunbulaSpace.xs),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  monogramOf(name),
                  style: style.copyWith(
                    color: emphasized
                        ? SunbulaColors.goldPale
                        : SunbulaColors.night,
                  ),
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.3),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
