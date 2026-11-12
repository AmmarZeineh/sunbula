import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/page_font_loader.dart';

/// Serves empty bytes for any asset, counting the requests.
class _Bundle extends CachingAssetBundle {
  final List<String> loads = [];

  @override
  Future<ByteData> load(String key) async {
    loads.add(key);
    return ByteData(0);
  }
}

void main() {
  late _Bundle bundle;
  late List<String> registered;
  late Completer<void> registration;

  PageFontLoader loader() => PageFontLoader(
    bundle: bundle,
    register: (family, bytes) {
      registered.add(family);
      return registration.future;
    },
  );

  setUp(() {
    bundle = _Bundle();
    registered = [];
    registration = Completer<void>();
  });

  test('names each page font and its bundled file', () {
    expect(PageFontLoader.familyOf(7), 'QCF_P007');
    expect(PageFontLoader.familyOf(604), 'QCF_P604');
    expect(PageFontLoader.assetOf(50), 'assets/mushaf/fonts/QCF_P050.TTF');
  });

  test('pages asking at the same time share one load', () async {
    final fonts = loader();
    final first = fonts.load(50);
    final second = fonts.load(50);
    expect(fonts.isLoaded(50), isFalse);

    registration.complete();
    await Future.wait([first, second]);

    expect(registered, ['QCF_P050']);
    expect(bundle.loads, ['assets/mushaf/fonts/QCF_P050.TTF']);
    expect(fonts.isLoaded(50), isTrue);
    await fonts.load(50);
    expect(registered, hasLength(1), reason: 'a loaded font is not reloaded');
  });

  test('a failed load is forgotten, so the next request tries again', () async {
    final fonts = loader();
    final failed = fonts.load(9);
    registration.completeError(StateError('no font'));
    await expectLater(failed, throwsStateError);
    expect(fonts.isLoaded(9), isFalse);

    registration = Completer<void>()..complete();
    await fonts.load(9);
    expect(registered, ['QCF_P009', 'QCF_P009']);
    expect(fonts.isLoaded(9), isTrue);
  });

  test('preloads the pages either side, within the mushaf', () {
    loader()
      ..preloadAround(1)
      ..preloadAround(604)
      ..preloadAround(300);
    expect(registered, ['QCF_P002', 'QCF_P603', 'QCF_P299', 'QCF_P301']);
  });

  test('a failed preload is not reported as uncaught', () async {
    loader().preloadAround(300);
    registration.completeError(StateError('no font'));
    // The test fails on an uncaught error in its zone.
    await pumpEventQueue();
  });

  test('refuses a page outside the mushaf', () {
    final fonts = loader();
    expect(() => fonts.load(0), throwsRangeError);
    expect(() => fonts.load(605), throwsRangeError);
    expect(registered, isEmpty);
  });
}
