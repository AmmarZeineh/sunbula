import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/renderer_config.dart';

void main() {
  group('MushafRendererKind', () {
    test('defaults to glyphExact without MUSHAF_RENDERER', () {
      expect(
        MushafRendererKind.fromEnvironment(),
        MushafRendererKind.glyphExact,
      );
      expect(MushafRendererKind.parse(''), MushafRendererKind.glyphExact);
    });

    test('reads each kind by name', () {
      expect(
        MushafRendererKind.parse('glyphExact'),
        MushafRendererKind.glyphExact,
      );
      expect(MushafRendererKind.parse('fallback'), MushafRendererKind.fallback);
    });

    test('an unknown name fails loudly instead of picking a renderer', () {
      expect(() => MushafRendererKind.parse('glyph'), throwsArgumentError);
    });
  });
}
