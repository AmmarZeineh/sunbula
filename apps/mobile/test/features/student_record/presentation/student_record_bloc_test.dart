import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';
import 'package:sunbula/features/student_record/presentation/student_record_bloc.dart';

import '../../../helpers/reported_errors.dart';
import 'student_record_fakes.dart';

void main() {
  late MushafRepository mushaf;
  late FakeStudentRecordRepository repository;
  late StudentRecordBloc bloc;

  setUpAll(() async => mushaf = await loadMushaf());

  setUp(() {
    repository = FakeStudentRecordRepository();
    bloc = StudentRecordBloc(
      repository: repository,
      studentId: 'student-1',
      mushaf: Future.value(mushaf),
      clock: DamascusClock(now: () => todayAt),
    );
  });

  tearDown(() => bloc.close());

  /// Refreshes and waits for the answer.
  Future<RecordError?> refresh() async {
    final done = Completer<RecordError?>();
    bloc.add(StudentRecordRefreshed(done: done));
    return done.future;
  }

  test('loads the record on start', () async {
    repository.records['student-1'] = omarRecord();
    expect(bloc.state, isA<StudentRecordLoading>());

    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();

    final loaded = bloc.state as StudentRecordLoaded;
    expect(loaded.record.fullName, 'عمر يوسف');
    expect(loaded.today, today);
    expect(loaded.cachedAt, isNull);
  });

  test('a first load that fails is a failed state, with the reason', () async {
    repository.loadFailures['student-1'] = [const RecordOffline()];

    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();

    expect((bloc.state as StudentRecordFailed).error, isA<RecordOffline>());
  });

  test('the retry of a failed load shows the record', () async {
    repository.records['student-1'] = omarRecord();
    repository.loadFailures['student-1'] = [const RecordRefused('NOT_ALLOWED')];
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();
    expect(bloc.state, isA<StudentRecordFailed>());

    expect(await refresh(), isNull);

    expect(bloc.state, isA<StudentRecordLoaded>());
  });

  test('a retry that fails again says why and stays failed', () async {
    repository.loadFailures['student-1'] = [
      const RecordOffline(),
      const RecordRefused('NOT_ALLOWED'),
    ];
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();

    final error = await refresh();

    expect(error, const RecordRefused('NOT_ALLOWED'));
    expect(
      (bloc.state as StudentRecordFailed).error,
      const RecordRefused('NOT_ALLOWED'),
    );
  });

  test('a refresh that fails keeps the record on screen', () async {
    repository.records['student-1'] = omarRecord();
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();
    final before = bloc.state;
    repository.loadFailures['student-1'] = [const RecordUnexpected()];

    final error = await refresh();

    expect(error, const RecordUnexpected());
    expect(bloc.state, same(before));
  });

  test('a refresh shows the newer record', () async {
    repository.records['student-1'] = omarRecord(name: 'عمر');
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();
    repository.records['student-1'] = omarRecord(name: 'عمر يوسف');

    expect(await refresh(), isNull);

    expect((bloc.state as StudentRecordLoaded).record.fullName, 'عمر يوسف');
  });

  test('the phone\'s copy is shown, and a refresh that still gets only the '
      'copy reports no connection', () async {
    final cachedAt = DateTime.utc(2026, 11, 10, 5, 15);
    repository.records['student-1'] = omarRecord(cachedAt: cachedAt);
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();
    expect((bloc.state as StudentRecordLoaded).cachedAt, cachedAt);

    expect(await refresh(), const RecordOffline());
    expect((bloc.state as StudentRecordLoaded).cachedAt, cachedAt);

    repository.records['student-1'] = omarRecord();
    expect(await refresh(), isNull);
    expect((bloc.state as StudentRecordLoaded).cachedAt, isNull);
  });

  test('a fresh record is not replaced by the older copy', () async {
    repository.records['student-1'] = omarRecord();
    bloc.add(const StudentRecordStarted());
    await pumpEventQueue();
    final fresh = bloc.state;
    repository.records['student-1'] = omarRecord(
      cachedAt: DateTime.utc(2026, 11, 9),
    );

    expect(await refresh(), const RecordOffline());

    expect(bloc.state, same(fresh));
  });

  test('refreshes asked together load one after the other', () async {
    repository.records['student-1'] = omarRecord();
    final gate = repository.loadGate = Completer<void>();
    bloc.add(const StudentRecordStarted());
    final first = Completer<RecordError?>();
    final second = Completer<RecordError?>();
    bloc
      ..add(StudentRecordRefreshed(done: first))
      ..add(StudentRecordRefreshed(done: second));
    await pumpEventQueue();
    expect(repository.loads, hasLength(1));

    gate.complete();
    await Future.wait([first.future, second.future]);

    expect(repository.loads, hasLength(3));
  });

  test('a mushaf that cannot be read is a failed state, not a hang', () async {
    final reported = captureReportedErrors();
    repository.records['student-1'] = omarRecord();
    final broken = StudentRecordBloc(
      repository: repository,
      studentId: 'student-1',
      mushaf: Future.error(StateError('no mushaf')),
      clock: DamascusClock(now: () => todayAt),
    );
    addTearDown(broken.close);

    broken.add(const StudentRecordStarted());
    await pumpEventQueue();

    expect(
      (broken.state as StudentRecordFailed).error,
      isA<RecordUnexpected>(),
    );
    expect(reported.single.exception, isA<StateError>());
  });

  group('paper sheet', () {
    Future<RecordError?> change(
      StudentRecordEvent Function(Completer<RecordError?> done) event,
    ) async {
      final done = Completer<RecordError?>();
      bloc.add(event(done));
      return done.future;
    }

    setUp(() async {
      repository.records['student-1'] = omarRecord();
      bloc.add(const StudentRecordStarted());
      await pumpEventQueue();
    });

    test('an added portion is saved, then the record reloaded', () async {
      repository.afterPaperChange = () =>
          repository.records['student-1'] = omarRecord(
            paper: const [
              PaperPortion(PaperKind.juz, 30, entryId: 'p-1'),
              PaperPortion(PaperKind.juz, 27, entryId: 'p-2'),
            ],
          );

      final error = await change(
        (done) =>
            PaperAdded(const [PaperPortion(PaperKind.juz, 27)], done: done),
      );

      expect(error, isNull);
      expect(repository.paperCalls, ['add student-1:JUZ 27']);
      expect(repository.loads, ['student-1', 'student-1']);
      final record = (bloc.state as StudentRecordLoaded).record;
      expect((record as CurrentStudentRecord).paper.map((p) => p.number), [
        30,
        27,
      ]);
    });

    test('a removed portion is revoked, then the record reloaded', () async {
      final error = await change((done) => PaperRemoved('p-1', done: done));

      expect(error, isNull);
      expect(repository.paperCalls, ['remove p-1']);
      expect(repository.loads, hasLength(2));
    });

    test('a change that fails says why and does not reload', () async {
      repository.failNextPaper = const RecordRefused('NOT_ALLOWED');

      final error = await change(
        (done) =>
            PaperAdded(const [PaperPortion(PaperKind.juz, 27)], done: done),
      );

      expect(error, const RecordRefused('NOT_ALLOWED'));
      expect(repository.loads, ['student-1']);
      expect(bloc.state, isA<StudentRecordLoaded>());
    });
  });
}
