import 'dart:async';

import 'package:flutter/services.dart';

/// Registers a font family from its bytes with the engine.
typedef FontRegistrar =
    Future<void> Function(String family, Future<ByteData> bytes);

/// Loads the QPC V1 font of a mushaf page (`QCF_P001` … `QCF_P604`) on
/// demand.
///
/// Each page's font is loaded once, however many pages ask for it at the
/// same time; a load that fails is forgotten, so the next request tries
/// again. Flutter cannot unload a font once it is registered, so a loaded
/// font stays for the life of the app (about 150 KB a page); a class opens
/// a few dozen pages at most.
class PageFontLoader {
  PageFontLoader({AssetBundle? bundle, FontRegistrar? register})
    : _bundle = bundle ?? rootBundle,
      _register = register ?? _registerWithEngine;

  final AssetBundle _bundle;
  final FontRegistrar _register;
  final Map<int, Future<void>> _loading = {};
  final Set<int> _loaded = {};

  /// The font family of [page]'s glyphs.
  static String familyOf(int page) => 'QCF_P${_three(page)}';

  /// The bundled font file of [page].
  static String assetOf(int page) =>
      'assets/mushaf/fonts/QCF_P${_three(page)}.TTF';

  /// Whether [page]'s font is ready to draw with.
  bool isLoaded(int page) => _loaded.contains(page);

  /// Loads [page]'s font, or completes at once when it is loaded already.
  /// Throws a [RangeError] for a page outside 1–604.
  Future<void> load(int page) {
    RangeError.checkValueInInterval(page, 1, 604, 'page');
    if (_loaded.contains(page)) {
      return Future.value();
    }
    return _loading[page] ??=
        _register(familyOf(page), _bundle.load(assetOf(page))).then(
          (_) {
            _loaded.add(page);
            unawaited(_loading.remove(page));
          },
          onError: (Object error, StackTrace stack) {
            unawaited(_loading.remove(page));
            Error.throwWithStackTrace(error, stack);
          },
        );
  }

  /// Starts loading the pages next to [page], so turning to them shows the
  /// text at once. Failures are left to the page's own [load].
  void preloadAround(int page) {
    for (final next in [page - 1, page + 1]) {
      if (next >= 1 && next <= 604) {
        load(next).ignore();
      }
    }
  }

  static String _three(int page) => page.toString().padLeft(3, '0');

  static Future<void> _registerWithEngine(
    String family,
    Future<ByteData> bytes,
  ) => (FontLoader(family)..addFont(bytes)).load();
}
