import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';
import 'package:sunbula/features/student_record/domain/surah_status.dart';
import 'package:sunbula/features/student_record/presentation/all_recitations_bloc.dart';
import 'package:sunbula/features/student_record/presentation/memorization_bloc.dart';
import 'package:sunbula/features/student_record/presentation/recitation_detail_bloc.dart';

import '../../../helpers/reported_errors.dart';
import 'student_record_fakes.dart';

void main() {
  late AssetMushafRepository mushaf;
  late FakeStudentRecordRepository repository;

  setUpAll(() async => mushaf = await loadMushaf());
  setUp(() => repository = FakeStudentRecordRepository());

  group('memorization', () {
    test('thirty arches and nothing open at first', () {
      final bloc = MemorizationBloc(record: omarRecord(), mushaf: mushaf);
      addTearDown(bloc.close);

      expect(bloc.state.juz, hasLength(30));
      expect(bloc.state.selected, isNull);
      expect(bloc.state.surahs, isEmpty);
    });

    test('tapping a juz opens its surahs, tapping another moves, tapping '
        'the open one closes it', () async {
      final bloc = MemorizationBloc(record: omarRecord(), mushaf: mushaf);
      addTearDown(bloc.close);

      bloc.add(const JuzTapped(28));
      await pumpEventQueue();
      expect(bloc.state.selected, 28);
      expect(bloc.state.selectedJuz!.fullPages, 8);
      expect(bloc.state.surahs.map((s) => s.surah).first, 58);
      expect(
        bloc.state.surahs.firstWhere((s) => s.surah == 59).status,
        SurahStatus.full,
      );

      bloc.add(const JuzTapped(30));
      await pumpEventQueue();
      expect(bloc.state.selected, 30);
      expect(bloc.state.surahs.first.surah, 78);

      bloc.add(const JuzTapped(30));
      await pumpEventQueue();
      expect(bloc.state.selected, isNull);
      expect(bloc.state.surahs, isEmpty);
    });

    test('a juz that does not exist is ignored', () async {
      final bloc = MemorizationBloc(record: omarRecord(), mushaf: mushaf);
      addTearDown(bloc.close);

      bloc
        ..add(const JuzTapped(0))
        ..add(const JuzTapped(31));
      await pumpEventQueue();

      expect(bloc.state.selected, isNull);
    });

    test('the newest recitation graded repeat marks a surah that is not '
        'whole', () async {
      final record = omarRecord();
      final bloc = MemorizationBloc(record: record, mushaf: mushaf);
      addTearDown(bloc.close);

      bloc.add(const JuzTapped(28));
      await pumpEventQueue();

      // omarRecord: surah 58 was recited last on Saturday and graded repeat.
      expect(
        bloc.state.surahs.firstWhere((s) => s.surah == 58).status,
        SurahStatus.repeat,
      );
      expect(
        bloc.state.surahs.firstWhere((s) => s.surah == 61).status,
        SurahStatus.partial,
      );
    });
  });

  group('all recitations', () {
    AllRecitationsBloc make() => AllRecitationsBloc(
      repository: repository,
      studentId: 'student-1',
      mushaf: Future.value(mushaf),
    );

    RecitationPage page(List<String> ids, String? next) => RecitationPage(
      items: [for (final id in ids) recitationOf(id: id)],
      next: next,
    );

    test('loads the first page, then the next one from its cursor', () async {
      repository.pages[null] = page(['a', 'b'], 'c1');
      repository.pages['c1'] = page(['c'], null);
      final bloc = make();
      addTearDown(bloc.close);

      bloc.add(const AllRecitationsStarted());
      await pumpEventQueue();
      var loaded = bloc.state as AllRecitationsLoaded;
      expect(loaded.items.map((r) => r.id), ['a', 'b']);
      expect(loaded.hasMore, isTrue);

      bloc.add(const AllRecitationsMoreRequested());
      await pumpEventQueue();
      loaded = bloc.state as AllRecitationsLoaded;
      expect(loaded.items.map((r) => r.id), ['a', 'b', 'c']);
      expect(loaded.hasMore, isFalse);
      expect(repository.cursors, [null, 'c1']);
    });

    test(
      'asking for more on the last page, or while loading, asks nothing',
      () async {
        repository.pages[null] = page(['a'], null);
        final bloc = make();
        addTearDown(bloc.close);
        bloc.add(const AllRecitationsStarted());
        await pumpEventQueue();

        bloc
          ..add(const AllRecitationsMoreRequested())
          ..add(const AllRecitationsMoreRequested());
        await pumpEventQueue();

        expect(repository.cursors, [null]);
      },
    );

    test('a failed first page is a failed state', () async {
      repository.failNextPage = const RecordOffline();
      final bloc = make();
      addTearDown(bloc.close);

      bloc.add(const AllRecitationsStarted());
      await pumpEventQueue();

      expect((bloc.state as AllRecitationsFailed).error, isA<RecordOffline>());

      repository.pages[null] = page(['a'], null);
      bloc.add(const AllRecitationsStarted());
      await pumpEventQueue();
      expect(bloc.state, isA<AllRecitationsLoaded>());
    });

    test('a failed next page keeps the list and can be asked again', () async {
      repository.pages[null] = page(['a'], 'c1');
      repository.pages['c1'] = page(['b'], null);
      final bloc = make();
      addTearDown(bloc.close);
      bloc.add(const AllRecitationsStarted());
      await pumpEventQueue();

      repository.failNextPage = const RecordOffline();
      bloc.add(const AllRecitationsMoreRequested());
      await pumpEventQueue();
      var loaded = bloc.state as AllRecitationsLoaded;
      expect(loaded.items.map((r) => r.id), ['a']);
      expect(loaded.moreFailure, isA<RecordOffline>());
      expect(loaded.loadingMore, isFalse);

      // Scrolling again does not ask again; only the person's retry does.
      bloc.add(const AllRecitationsMoreRequested());
      await pumpEventQueue();
      expect(repository.cursors, [null, 'c1']);

      bloc.add(const AllRecitationsMoreRequested(retry: true));
      await pumpEventQueue();
      loaded = bloc.state as AllRecitationsLoaded;
      expect(loaded.items.map((r) => r.id), ['a', 'b']);
      expect(loaded.moreFailure, isNull);
    });

    test('a mushaf that cannot be read fails the list', () async {
      final reported = captureReportedErrors();
      final bloc = AllRecitationsBloc(
        repository: repository,
        studentId: 'student-1',
        mushaf: Future.error(StateError('no mushaf')),
      );
      addTearDown(bloc.close);

      bloc.add(const AllRecitationsStarted());
      await pumpEventQueue();

      expect(bloc.state, isA<AllRecitationsFailed>());
      expect(reported, hasLength(1));
    });
  });

  group('recitation detail', () {
    RecitationDetailBloc make({
      RecordedRecitation? recitation,
      String? id,
      String? name,
    }) => RecitationDetailBloc(
      repository: repository,
      studentId: 'student-1',
      mushaf: Future.value(mushaf),
      recitation: recitation,
      recitationId: id,
      studentName: name,
    );

    Future<RecordedRecitation> twoPages() async {
      final page = await mushaf.page(582);
      final next = await mushaf.page(583);
      return recitationOf(
        mistakes: [
          (word: page.lines[3].words[1].ref, type: MistakeType.forgot),
          (word: page.lines[6].words[0].ref, type: MistakeType.diacritics),
          (word: next.lines[2].words[0].ref, type: MistakeType.forgot),
        ],
      );
    }

    test('a recitation the caller has opens on its first page with only that '
        'page\'s mistakes', () async {
      final recitation = await twoPages();
      final bloc = make(recitation: recitation, name: 'عمر يوسف');
      addTearDown(bloc.close);

      bloc.add(const RecitationDetailStarted());
      await pumpEventQueue();

      final ready = bloc.state as RecitationDetailReady;
      expect(ready.page.number, 582);
      expect(ready.studentName, 'عمر يوسف');
      expect(ready.marks.length, 2);
      expect(ready.counts, {MistakeType.forgot: 1, MistakeType.diacritics: 1});
      expect(ready.hasPrevious, isFalse);
      expect(ready.hasNext, isTrue);
      expect(repository.recitationLookups, isEmpty);
      expect(repository.loads, isEmpty);
    });

    test(
      'moves between the recitation\'s pages and stops at the ends',
      () async {
        final bloc = make(recitation: await twoPages(), name: 'عمر');
        addTearDown(bloc.close);
        bloc.add(const RecitationDetailStarted());
        await pumpEventQueue();

        bloc.add(const RecitationDetailPageMoved(forward: true));
        await pumpEventQueue();
        var ready = bloc.state as RecitationDetailReady;
        expect(ready.page.number, 583);
        expect(ready.index, 1);
        expect(ready.counts, {MistakeType.forgot: 1});
        expect(ready.hasNext, isFalse);

        bloc.add(const RecitationDetailPageMoved(forward: true));
        await pumpEventQueue();
        expect((bloc.state as RecitationDetailReady).index, 1);

        bloc
          ..add(const RecitationDetailPageMoved(forward: false))
          ..add(const RecitationDetailPageMoved(forward: false));
        await pumpEventQueue();
        ready = bloc.state as RecitationDetailReady;
        expect(ready.page.number, 582);
      },
    );

    test('by ids: loads the recitation and looks the name up', () async {
      repository.byId['r-1'] = recitationOf();
      repository.records['student-1'] = omarRecord();
      final bloc = make(id: 'r-1');
      addTearDown(bloc.close);

      bloc.add(const RecitationDetailStarted());
      await pumpEventQueue();

      final ready = bloc.state as RecitationDetailReady;
      expect(ready.studentName, 'عمر يوسف');
      expect(repository.recitationLookups, ['r-1']);
    });

    test('by ids: a name that cannot be looked up leaves the title without '
        'one', () async {
      repository.byId['r-1'] = recitationOf();
      repository.loadFailures['student-1'] = [const RecordOffline()];
      final bloc = make(id: 'r-1');
      addTearDown(bloc.close);

      bloc.add(const RecitationDetailStarted());
      await pumpEventQueue();

      expect((bloc.state as RecitationDetailReady).studentName, isNull);
    });

    test(
      'a recitation that cannot be loaded fails, and the retry loads it',
      () async {
        repository.byId['r-1'] = recitationOf();
        repository.failNextLookup = const RecordRefused('RECITATION_NOT_FOUND');
        final bloc = make(id: 'r-1', name: 'عمر');
        addTearDown(bloc.close);

        final first = Completer<RecordError?>();
        bloc.add(RecitationDetailStarted(done: first));
        expect(await first.future, const RecordRefused('RECITATION_NOT_FOUND'));
        expect(bloc.state, isA<RecitationDetailFailed>());

        final second = Completer<RecordError?>();
        bloc.add(RecitationDetailStarted(done: second));
        expect(await second.future, isNull);
        expect(bloc.state, isA<RecitationDetailReady>());
      },
    );

    test('a recitation with no pages recorded opens on the page of its first '
        'ayah', () async {
      final bloc = make(
        recitation: recitationOf(
          pages: const [],
          range: AyahRange(const AyahRef(78, 1), const AyahRef(78, 5)),
        ),
        name: 'عمر',
      );
      addTearDown(bloc.close);

      bloc.add(const RecitationDetailStarted());
      await pumpEventQueue();

      expect((bloc.state as RecitationDetailReady).page.number, 582);
    });

    test('marks of words that are not on the page are not drawn', () async {
      final bloc = make(
        recitation: recitationOf(
          pages: const [582],
          mistakes: [(word: const WordRef(2, 1, 1), type: MistakeType.forgot)],
        ),
        name: 'عمر',
      );
      addTearDown(bloc.close);

      bloc.add(const RecitationDetailStarted());
      await pumpEventQueue();

      expect((bloc.state as RecitationDetailReady).marks, isEmpty);
    });
  });
}
