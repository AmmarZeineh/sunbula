import 'dart:async';

import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_page.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/surah.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/recitation/domain/recitation_record.dart';
import 'package:sunbula/features/recitation/domain/recitation_repository.dart';

/// A recitation repository the test steers: earlier mistakes by page, held
/// back until the test completes them, and saves it can fail or hold.
class FakeRecitationRepository implements RecitationRepository {
  /// What [previousMistakes] answers per page, at once, unless the page is
  /// in [held].
  final Map<int, Map<WordRef, MistakeType>> previous = {};

  /// Pages whose answer waits for the completer.
  final Map<int, Completer<Map<WordRef, MistakeType>>> held = {};

  /// Pages whose lookup fails.
  final Set<int> failing = {};

  final List<RecitationRecord> saved = [];

  /// When set, [save] waits for it.
  Completer<void>? saveGate;

  /// Thrown by the next [save], once.
  Object? failNextSave;

  int lookups = 0;

  @override
  Future<void> save(RecitationRecord record) async {
    saved.add(record);
    await saveGate?.future;
    final failure = failNextSave;
    if (failure != null) {
      failNextSave = null;
      saved.remove(record);
      throw failure;
    }
  }

  @override
  Future<Map<WordRef, MistakeType>> previousMistakes(
    String studentId,
    int page,
  ) {
    lookups++;
    if (failing.contains(page)) {
      return Future.error(StateError('no mistakes for page $page'));
    }
    final gate = held[page];
    if (gate != null) {
      return gate.future;
    }
    return Future.value(previous[page] ?? const {});
  }
}

/// A mushaf that delegates to a real one, with pages the test can hold back
/// or fail.
class SteeredMushaf implements MushafRepository {
  @override
  int juzOf(AyahRef a) => throw UnimplementedError();

  @override
  AyahRef juzStart(int n) => throw UnimplementedError();

  SteeredMushaf(this._real);

  final MushafRepository _real;

  final Map<int, Completer<void>> held = {};
  final Set<int> failing = {};
  int loads = 0;

  @override
  Future<MushafPage> page(int number) async {
    loads++;
    if (failing.contains(number)) {
      throw StateError('page $number is unreadable');
    }
    await held[number]?.future;
    return _real.page(number);
  }

  @override
  int pageOf(AyahRef a) => _real.pageOf(a);

  @override
  List<AyahRef> ayahsOnPage(int page) => _real.ayahsOnPage(page);

  @override
  Surah surah(int n) => _real.surah(n);

  @override
  AyahRange rangeOfPages(int from, int to) => _real.rangeOfPages(from, to);
}
