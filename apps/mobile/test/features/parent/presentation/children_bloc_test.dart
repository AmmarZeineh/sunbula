import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/parent/presentation/children_bloc.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';

import '../../../helpers/reported_errors.dart';
import '../../student_record/presentation/student_record_fakes.dart';

const omar = GuardianRole(
  studentId: 'omar',
  studentName: 'عمر يوسف',
  mosqueName: 'مسجد الإيمان',
);
const sara = GuardianRole(studentId: 'sara', studentName: 'سارة يوسف');

void main() {
  late AssetMushafRepository mushaf;
  late FakeStudentRecordRepository repository;

  setUpAll(() async => mushaf = await loadMushaf());

  setUp(() {
    repository = FakeStudentRecordRepository()
      ..records['omar'] = omarRecord(id: 'omar')
      ..records['sara'] = omarRecord(id: 'sara', name: 'سارة يوسف');
  });

  ChildrenBloc make([List<GuardianRole> children = const [omar, sara]]) {
    final bloc = ChildrenBloc(
      repository: repository,
      children: children,
      mushaf: Future.value(mushaf),
      clock: DamascusClock(now: () => todayAt),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  ChildLoad loadOf(ChildrenBloc bloc, String id) =>
      bloc.state.entries.firstWhere((e) => e.role.studentId == id).load;

  test('starts with every child loading', () {
    final bloc = make();

    expect(
      bloc.state.entries.map((e) => e.load),
      everyElement(isA<ChildLoading>()),
    );
    expect(bloc.state.mushaf, isNull);
    expect(bloc.state.today, today);
  });

  test(
    'loads every child\'s record, all requested before any answers',
    () async {
      final gate = repository.loadGate = Completer<void>();
      final bloc = make()..add(const ChildrenStarted());
      await pumpEventQueue();
      expect(repository.loads, ['omar', 'sara']);

      gate.complete();
      await pumpEventQueue();

      expect(loadOf(bloc, 'omar'), isA<ChildLoaded>());
      expect(loadOf(bloc, 'sara'), isA<ChildLoaded>());
      expect(bloc.state.mushaf, isNotNull);
    },
  );

  test('a child that fails does not hold the other back, and its retry loads '
      'it', () async {
    repository.loadFailures['sara'] = [const RecordOffline()];
    final bloc = make()..add(const ChildrenStarted());
    await pumpEventQueue();

    expect(loadOf(bloc, 'omar'), isA<ChildLoaded>());
    expect((loadOf(bloc, 'sara') as ChildFailed).error, isA<RecordOffline>());

    bloc.add(const ChildRetried('sara'));
    await pumpEventQueue();
    expect(loadOf(bloc, 'sara'), isA<ChildLoaded>());
  });

  test('a refresh that fails keeps the record on screen', () async {
    final bloc = make()..add(const ChildrenStarted());
    await pumpEventQueue();
    final before = loadOf(bloc, 'omar');
    repository.loadFailures['omar'] = [const RecordUnexpected()];

    final done = Completer<void>();
    bloc.add(ChildrenRefreshed(done: done));
    await done.future;

    expect(loadOf(bloc, 'omar'), same(before));
  });

  test('the phone\'s copy does not replace a fresh record', () async {
    final bloc = make()..add(const ChildrenStarted());
    await pumpEventQueue();
    final fresh = loadOf(bloc, 'omar');
    repository.records['omar'] = omarRecord(
      id: 'omar',
      cachedAt: DateTime.utc(2026, 11, 9),
    );

    final done = Completer<void>();
    bloc.add(ChildrenRefreshed(done: done));
    await done.future;

    expect(loadOf(bloc, 'omar'), same(fresh));
  });

  test('the recitations of all loaded children merge, newest first', () async {
    repository.records['sara'] = omarRecord(
      id: 'sara',
      name: 'سارة يوسف',
      recitations: [recitationOf(id: 's-1', at: DateTime.utc(2026, 11, 9, 7))],
    );
    final bloc = make()..add(const ChildrenStarted());
    await pumpEventQueue();

    final merged = bloc.state.recitations;

    expect(merged.first.recitation.id, 'r-1');
    expect(merged.where((m) => m.studentName == 'سارة يوسف'), hasLength(1));
    expect(merged.where((m) => m.studentName == 'عمر يوسف'), hasLength(3));
    final times = merged.map((m) => m.recitation.recordedAt).toList();
    expect(times, [...times]..sort((a, b) => b.compareTo(a)));
  });

  test('a mushaf that cannot be read fails every row', () async {
    final bloc = ChildrenBloc(
      repository: repository,
      children: const [omar],
      mushaf: Future.error(StateError('no mushaf')),
      clock: DamascusClock(now: () => todayAt),
    );
    addTearDown(bloc.close);
    final reported = captureReportedErrors();

    bloc.add(const ChildrenStarted());
    await pumpEventQueue();

    expect(loadOf(bloc, 'omar'), isA<ChildFailed>());
    expect(reported, hasLength(1));
  });
}
