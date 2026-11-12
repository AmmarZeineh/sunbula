import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/design/tokens.dart';
import '../../domain/ayah_end.dart';
import '../../domain/mistake_mark.dart';
import '../../domain/mushaf_line.dart';
import '../../domain/mushaf_page.dart';
import '../../domain/mushaf_word.dart';
import '../../domain/word_ref.dart';
import 'mistake_colors.dart';

/// The lines a full printed page holds; every line gets a fifteenth of the
/// page's height, and a shorter page (1 and 2) is centered in it.
const int mushafLinesPerPage = 15;

/// Lays out [page] as the printed mushaf does, in one font [family]: one
/// line slot per line, the ayah lines justified across the width (or
/// centered, where the printed line is), words and ayah ends in reading
/// order from the right.
///
/// One font size serves the whole page: the largest at which the widest
/// line fits the width and a line fits its slot. Both renderers draw on
/// this grid, so a word sits on the same line in either.
class MushafLineGrid extends StatefulWidget {
  const MushafLineGrid({
    super.key,
    required this.page,
    required this.family,
    required this.wordText,
    required this.endText,
    required this.marks,
    this.previous = const {},
    required this.otherLine,
    this.onWordTap,
  });

  final MushafPage page;
  final String family;

  /// What [family] draws for a word, and for an ayah end.
  final String Function(MushafWord word) wordText;
  final String Function(AyahEnd end) endText;

  final Map<WordRef, MistakeMark> marks;

  /// Last time's mistakes on the page, underlined faintly.
  final Set<WordRef> previous;
  final Widget Function(MushafLine line) otherLine;
  final ValueChanged<WordRef>? onWordTap;

  @override
  State<MushafLineGrid> createState() => _MushafLineGridState();
}

/// The gap between two pieces of a line, in ems: the least the justified
/// lines keep, and what the centered lines use.
const double _gapEm = 0.2;

/// Font sizes are measured once at this size; widths scale with the size.
const double _measureSize = 100;

/// A little room left over, so rounding never makes a line overflow.
const double _fitSlack = 0.98;

class _MushafLineGridState extends State<MushafLineGrid> {
  /// Each ayah line's pieces, in reading order, with their widths at
  /// [_measureSize].
  late List<List<_Piece>?> _lines;

  @override
  void initState() {
    super.initState();
    _lines = _measure();
  }

  @override
  void didUpdateWidget(MushafLineGrid old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page ||
        old.family != widget.family ||
        old.wordText != widget.wordText ||
        old.endText != widget.endText) {
      _lines = _measure();
    }
  }

  List<List<_Piece>?> _measure() {
    final painter = TextPainter(
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    );
    final style = SunbulaType.mushaf(
      widget.family,
      _measureSize,
      SunbulaColors.ink,
    );
    double widthOf(String text) {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout();
      return painter.width;
    }

    try {
      return [
        for (final line in widget.page.lines)
          if (line.type == MushafLineType.ayah)
            _piecesOf(line, widthOf).toList()
          else
            null,
      ];
    } finally {
      painter.dispose();
    }
  }

  /// [line]'s words in reading order, each ayah end after the word it
  /// follows, measured by [widthOf].
  Iterable<_Piece> _piecesOf(
    MushafLine line,
    double Function(String text) widthOf,
  ) sync* {
    _Piece end(AyahEnd e) {
      final text = widget.endText(e);
      return _Piece(text, widthOf(text));
    }

    var next = 0;
    for (var i = 0; i <= line.words.length; i++) {
      while (next < line.ayahEnds.length && line.ayahEnds[next].after == i) {
        yield end(line.ayahEnds[next++]);
      }
      if (i < line.words.length) {
        final word = line.words[i];
        final text = widget.wordText(word);
        yield _Piece(text, widthOf(text), word: word);
      }
    }
  }

  /// The page's font size for a [width] by [lineHeight] line slot.
  double _fontSize(double width, double lineHeight) {
    var size = lineHeight;
    for (final pieces in _lines) {
      if (pieces == null || pieces.isEmpty) {
        continue;
      }
      final natural =
          pieces.fold<double>(0, (sum, p) => sum + p.width) +
          _gapEm * _measureSize * (pieces.length - 1);
      size = math.min(size, _measureSize * width / natural);
    }
    return size * _fitSlack;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      assert(
        constraints.hasBoundedWidth && constraints.hasBoundedHeight,
        'A mushaf page needs a bounded width and height to lay out.',
      );
      final width = constraints.maxWidth;
      final lineHeight = constraints.maxHeight / mushafLinesPerPage;
      final size = _fontSize(width, lineHeight);
      final lines = widget.page.lines;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < lines.length; i++)
            SizedBox(
              width: width,
              height: lineHeight,
              child: switch (_lines[i]) {
                final pieces? => _line(lines[i], pieces, size, lineHeight),
                null => widget.otherLine(lines[i]),
              },
            ),
        ],
      );
    },
  );

  Widget _line(
    MushafLine line,
    List<_Piece> pieces,
    double size,
    double lineHeight,
  ) {
    final gap = _gapEm * size;
    final children = [for (final p in pieces) _piece(p, size, lineHeight)];
    return Row(
      textDirection: TextDirection.rtl,
      mainAxisAlignment: line.centered
          ? MainAxisAlignment.center
          : MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: line.centered ? gap : 0),
          children[i],
        ],
      ],
    );
  }

  Widget _piece(_Piece piece, double size, double lineHeight) {
    final word = piece.word;
    final text = Text(
      piece.text,
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      // The approved mockup draws the ayah ends in gold.
      style: SunbulaType.mushaf(
        widget.family,
        size,
        word == null ? SunbulaColors.gold : SunbulaColors.ink,
      ),
    );
    if (word == null) {
      return ExcludeSemantics(child: text);
    }
    final mark = widget.marks[word.ref];
    final onTap = widget.onWordTap;
    // The whole height of the line is the word's tap target, as the
    // finger lands on the page, not on the ink.
    return GestureDetector(
      key: ValueKey<WordRef>(word.ref),
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap(word.ref),
      // A page font's glyph is a private-use code point a screen reader
      // cannot read: every renderer announces the word's Unicode text.
      child: Semantics(
        label: word.text,
        button: onTap != null,
        excludeSemantics: true,
        child: SizedBox(
          height: lineHeight,
          child: Center(
            child: switch (mark) {
              final mark? => _Marked(type: mark.type, size: size, child: text),
              null when widget.previous.contains(word.ref) => _Previous(
                size: size,
                child: text,
              ),
              null => text,
            },
          ),
        ),
      ),
    );
  }
}

/// A marked word as the approved class mockup draws it: its type's soft
/// tint behind the word, underlined in the type's ink.
class _Marked extends StatelessWidget {
  const _Marked({required this.type, required this.size, required this.child});

  final MistakeType type;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: mistakeTint(type),
      border: Border(
        bottom: BorderSide(color: mistakeInk(type), width: size * 0.06),
      ),
    ),
    child: child,
  );
}

/// A word the student got wrong last time on this page, as the approved
/// mockup draws it: a dashed underline in the muted ink.
class _Previous extends StatelessWidget {
  const _Previous({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: const ValueKey('previous-mistake'),
    foregroundPainter: _DashedUnderline(
      color: SunbulaColors.mute,
      // At least the mockup's 1.5 px dashes, so it reads on a small page.
      width: math.max(1.5, size * 0.08),
      dash: math.max(3, size * 0.15),
    ),
    child: child,
  );
}

class _DashedUnderline extends CustomPainter {
  const _DashedUnderline({
    required this.color,
    required this.width,
    required this.dash,
  });

  final Color color;
  final double width;
  final double dash;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    final y = size.height - width / 2;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedUnderline old) =>
      old.color != color || old.width != width || old.dash != dash;
}

/// A word or an ayah end on a line.
final class _Piece {
  const _Piece(this.text, this.width, {this.word});

  final String text;

  /// At [_measureSize].
  final double width;

  /// The word, or null for an ayah end.
  final MushafWord? word;
}
