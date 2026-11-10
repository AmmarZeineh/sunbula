import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/recitation/presentation/recitation_bloc.dart';

import '../../../helpers/reported_errors.dart';
import 'recitation_fakes.dart';

const _a = WordRef(78, 2, 1);
const _b = WordRef(78, 20, 3);

void main() {
  late AssetMushafRepository real;
  setUpAll(() async => real = await AssetMushafRepository.load());

  late FakeRecitationRepository repository;
  late SteeredMushaf mushaf;
  late RecitationBloc bloc;

  setUp(() {
    repository = FakeRecitationRepository();
    mushaf = SteeredMushaf(real);
    bloc = RecitationBloc(
      repository: repository,
      mushaf: mushaf,
      studentId: 'student-1',
    );
  });
  tearDown(() => bloc.close());

  RecitationInProgress progress() => bloc.state as RecitationInProgress;

  Future<void> start([int page = 582]) async {
    bloc.add(StartPageChosen(page));
    await pumpEventQueue();
  }

  Future<void> settle() => pumpEventQueue();

  test(
    'it waits for a page, then loads it with the earlier mistakes',
    () async {
      repository.previous[582] = {_a: MistakeType.forgot};
      expect(bloc.state, isA<RecitationPicking>());

      await start();

      expect(progress().draft.lastPage, 582);
      expect(progress().page?.number, 582);
      expect(progress().previous, {_a: MistakeType.forgot});
      expect(progress().showPrevious, isTrue);
    },
  );

  test('a page outside the mushaf is not started', () async {
    bloc.add(const StartPageChosen(0));
    bloc.add(const StartPageChosen(605));
    await settle();
    expect(bloc.state, isA<RecitationPicking>());
  });

  test('the draft changes at once while the page loads', () async {
    mushaf.held[582] = Completer<void>();
    bloc.add(const StartPageChosen(582));
    await settle();
    expect(progress().draft.lastPage, 582);
    expect(progress().page, isNull);
    expect(progress().pageFailed, isFalse);

    bloc.add(const WordMarked(_a, MistakeType.forgot));
    await settle();
    expect(progress().draft.marks, {_a: MistakeType.forgot});
    mushaf.held[582]!.complete();
    await settle();
    expect(progress().page?.number, 582);
  });

  group('a fast second next', () {
    test('never shows the older page or its earlier mistakes', () async {
      await start();
      repository.previous[583] = {_a: MistakeType.tajweed};
      repository.previous[584] = {_b: MistakeType.prompted};
      mushaf.held[583] = Completer<void>();
      repository.held[583] = Completer();

      bloc.add(const NextPageRequested());
      await settle();
      expect(progress().draft.lastPage, 583);
      bloc.add(const NextPageRequested());
      await settle();
      expect(progress().draft.lastPage, 584);
      expect(progress().page?.number, 584);
      expect(progress().previous, {_b: MistakeType.prompted});

      // The older answers arrive late and are dropped.
      mushaf.held[583]!.complete();
      repository.held[583]!.complete({_a: MistakeType.tajweed});
      await settle();
      expect(progress().page?.number, 584);
      expect(progress().previous, {_b: MistakeType.prompted});
    });

    test('the older page arriving last does not replace the newer', () async {
      await start();
      mushaf.held[583] = Completer<void>();
      bloc.add(const NextPageRequested());
      await settle();
      bloc.add(const NextPageRequested());
      await settle();
      expect(progress().page?.number, 584);
      mushaf.held[583]!.complete();
      await settle();
      expect(progress().page?.number, 584);
      expect(progress().draft.pages, [582, 583, 584]);
    });

    test('a turn clears the page and the earlier mistakes at once', () async {
      repository.previous[582] = {_a: MistakeType.forgot};
      await start();
      mushaf.held[583] = Completer<void>();
      bloc.add(const NextPageRequested());
      await settle();
      expect(progress().page, isNull);
      expect(progress().previous, isEmpty);
    });
  });

  test('next on the last page of the mushaf does nothing', () async {
    await start(604);
    final before = progress();
    bloc.add(const NextPageRequested());
    await settle();
    expect(bloc.state, same(before));
    expect(progress().draft.lastPage, 604);
    expect(mushaf.loads, 1);
  });

  group('failures', () {
    test('earlier mistakes failing are reported and count as none', () async {
      final reported = captureReportedErrors();
      repository.failing.add(582);

      await start();

      expect(reported, hasLength(1));
      expect(progress().page?.number, 582);
      expect(progress().pageFailed, isFalse);
      expect(progress().previous, isEmpty);
    });

    test('a page failing is reported and can be retried', () async {
      final reported = captureReportedErrors();
      mushaf.failing.add(582);

      await start();

      expect(reported, hasLength(1));
      expect(progress().page, isNull);
      expect(progress().pageFailed, isTrue);

      mushaf.failing.clear();
      repository.previous[582] = {_a: MistakeType.hesitation};
      bloc.add(const PageRetryRequested());
      await settle();

      expect(progress().pageFailed, isFalse);
      expect(progress().page?.number, 582);
      expect(progress().previous, {_a: MistakeType.hesitation});
    });

    test('a retry with nothing failed does nothing', () async {
      await start();
      final loads = mushaf.loads;
      bloc.add(const PageRetryRequested());
      await settle();
      expect(mushaf.loads, loads);
    });
  });

  test('toggling the earlier mistakes shows and hides them', () async {
    await start();
    bloc.add(const PreviousToggled());
    await settle();
    expect(progress().showPrevious, isFalse);
    bloc.add(const PreviousToggled());
    await settle();
    expect(progress().showPrevious, isTrue);
  });

  test('marking and removing a mark', () async {
    await start();
    bloc.add(const WordMarked(_a, MistakeType.forgot));
    bloc.add(const WordMarked(_a, MistakeType.tajweed));
    bloc.add(const WordMarked(_b, MistakeType.hesitation));
    bloc.add(const MarkRemoved(_b));
    await settle();
    expect(progress().draft.marks, {_a: MistakeType.tajweed});
  });

  group('editing the range', () {
    test('tells how many marks fell outside, once', () async {
      await start();
      bloc.add(const NextPageRequested());
      bloc.add(const WordMarked(_a, MistakeType.forgot));
      bloc.add(const WordMarked(_b, MistakeType.diacritics));
      bloc.add(const WordMarked(WordRef(79, 3, 1), MistakeType.prompted));
      await settle();

      bloc.add(RangeEdited(AyahRange(AyahRef(78, 1), AyahRef(78, 16))));
      await settle();
      expect(progress().droppedNotice, 2);
      expect(progress().draft.marks, {_a: MistakeType.forgot});

      bloc.add(const NoticeShown());
      await settle();
      expect(progress().droppedNotice, isNull);
    });

    test('says nothing when no mark fell outside', () async {
      await start();
      bloc.add(RangeEdited(AyahRange(AyahRef(78, 1), AyahRef(78, 40))));
      await settle();
      expect(progress().droppedNotice, isNull);
      expect(progress().draft.editedRange, isNotNull);
    });
  });

  group('saving', () {
    Future<void> ready() async {
      await start();
      bloc.add(const WordMarked(_a, MistakeType.forgot));
      await settle();
    }

    test('needs a grade, and a note and mistakes within the limits', () async {
      await ready();
      bloc.add(const SaveRequested());
      await settle();
      expect(repository.saved, isEmpty);
      expect(progress().saving, isFalse);

      bloc.add(const GradeChosen(RecitationGrade.good));
      bloc.add(NoteChanged('ن' * 1001));
      await settle();
      bloc.add(const SaveRequested());
      await settle();
      expect(repository.saved, isEmpty);

      bloc.add(const NoteChanged('جيد'));
      await settle();
      bloc.add(const SaveRequested());
      await settle();
      expect(repository.saved, hasLength(1));
      expect(progress().saved, isTrue);
      expect(progress().saving, isFalse);
    });

    test('saves the draft as a record, once on a double tap', () async {
      await ready();
      bloc.add(const GradeChosen(RecitationGrade.excellent));
      bloc.add(const NoteChanged('  أحسنت  '));
      await settle();
      repository.saveGate = Completer<void>();

      bloc.add(const SaveRequested());
      bloc.add(const SaveRequested());
      await settle();
      expect(progress().saving, isTrue);
      expect(repository.saved, hasLength(1));

      repository.saveGate!.complete();
      bloc.add(const SaveRequested());
      await settle();
      expect(repository.saved, hasLength(1));
      final record = repository.saved.single;
      expect(record.studentId, 'student-1');
      expect(record.grade, RecitationGrade.excellent);
      expect(record.note, 'أحسنت');
      expect(record.mistakes.single.word, _a);
      expect(progress().saved, isTrue);
    });

    test('a failed save is reported, shown once and keeps the draft', () async {
      final reported = captureReportedErrors();
      await ready();
      bloc.add(const GradeChosen(RecitationGrade.veryGood));
      await settle();
      repository.failNextSave = StateError('offline queue failed');

      bloc.add(const SaveRequested());
      await settle();

      expect(reported, hasLength(1));
      expect(progress().saving, isFalse);
      expect(progress().saved, isFalse);
      expect(progress().saveFailure, isA<StateError>());
      expect(progress().draft.marks, {_a: MistakeType.forgot});
      expect(progress().draft.grade, RecitationGrade.veryGood);

      bloc.add(const SaveFailureShown());
      await settle();
      expect(progress().saveFailure, isNull);

      bloc.add(const SaveRequested());
      await settle();
      expect(progress().saved, isTrue);
      expect(repository.saved, hasLength(1));
    });

    test('nothing changes the draft while it is being saved', () async {
      await ready();
      bloc.add(const GradeChosen(RecitationGrade.good));
      await settle();
      repository.saveGate = Completer<void>();
      bloc.add(const SaveRequested());
      await settle();

      bloc.add(const WordMarked(_b, MistakeType.prompted));
      bloc.add(const NoteChanged('late'));
      bloc.add(const NextPageRequested());
      await settle();

      expect(progress().draft.marks, {_a: MistakeType.forgot});
      expect(progress().draft.note, '');
      expect(progress().draft.lastPage, 582);
      repository.saveGate!.complete();
      await settle();
    });
  });
}
