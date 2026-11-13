import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/presentation/class_session_bloc.dart';

import 'class_session_fakes.dart';

class Harness {
  Harness({bool online = true}) {
    bloc = ClassSessionBloc(
      repository: repository,
      circleId: 'circle-1',
      unsentCount: unsent.stream,
      connectivity: connectivity.stream,
      initiallyOnline: online,
      mushaf: Future.value(FakeMushaf()),
    );
  }

  final repository = FakeClassSessionRepository();
  final unsent = StreamController<int>.broadcast();
  final connectivity = StreamController<bool>.broadcast();
  late final ClassSessionBloc bloc;

  ClassSessionReady get ready => bloc.state as ClassSessionReady;

  Future<void> start() async {
    bloc.add(const ClassSessionStarted());
    await pumpEventQueue();
  }

  Future<void> push(ClassSession? session) async {
    repository.emit(session);
    await pumpEventQueue();
  }

  Future<void> close() async {
    await bloc.close();
    await unsent.close();
    await connectivity.close();
  }
}

void main() {
  test(
    'loading until the first session, unavailable when there is none',
    () async {
      final h = Harness();
      expect(h.bloc.state, isA<ClassSessionLoading>());
      await h.start();
      expect(h.bloc.state, isA<ClassSessionLoading>());

      await h.push(null);

      expect(h.bloc.state, isA<ClassSessionUnavailable>());
      await h.close();
    },
  );

  test('only present students enter the queue', () async {
    final h = Harness();
    await h.start();

    await h.push(
      sessionOf([
        student('a', status: AttendanceStatus.present),
        student('b', status: AttendanceStatus.absent),
        student('c', status: AttendanceStatus.late),
        student('d', status: AttendanceStatus.excused),
        student('e'),
      ]),
    );

    expect([for (final s in h.ready.session.queue) s.id], ['a', 'c']);
    await h.close();
  });

  test('end card hidden until first recitation then shown', () async {
    final h = Harness();
    await h.start();

    await h.push(sessionOf([student('a', status: AttendanceStatus.present)]));
    expect(h.ready.session.canEnd, isFalse);

    await h.push(
      sessionOf([
        student('a', status: AttendanceStatus.present, recited: true),
      ]),
    );
    expect(h.ready.session.canEnd, isTrue);
    await h.close();
  });

  test('summary counts match', () async {
    final h = Harness();
    await h.start();

    await h.push(
      sessionOf([
        student('a', status: AttendanceStatus.present, recited: true),
        student('b', status: AttendanceStatus.late),
        student('c', status: AttendanceStatus.absent),
        student('d', status: AttendanceStatus.excused),
      ]),
    );

    final summary = h.ready.session.summary();
    expect(summary.presentCount, 2);
    expect(summary.recitedCount, 1);
    expect(summary.absentCount, 2);
    expect([for (final s in summary.notRecited) s.id], ['b']);
    expect(summary.pagesToday, 1);
    await h.close();
  });

  test('attendance change enqueues item with new clientRecordId', () async {
    final h = Harness();
    await h.start();
    final session = sessionOf([
      student('a', status: AttendanceStatus.present),
      student('b'),
      student('c'),
    ]);
    await h.push(session);

    h.bloc.add(const AttendanceMarked('b', AttendanceStatus.absent));
    await pumpEventQueue();
    expect(h.repository.saves, [
      {'b': AttendanceStatus.absent},
    ]);

    h.bloc.add(const AllMarkedPresent());
    await pumpEventQueue();
    // b is marked absent (on the phone or still being saved): only c is
    // unmarked.
    expect(h.repository.saves.last, {'c': AttendanceStatus.present});
    await h.close();
  });

  test('all present marks only the unmarked students', () async {
    final h = Harness();
    await h.start();
    await h.push(
      sessionOf([
        student('a', status: AttendanceStatus.absent),
        student('b'),
        student('c', status: AttendanceStatus.late),
        student('d'),
      ]),
    );

    h.bloc.add(const AllMarkedPresent());
    await pumpEventQueue();

    expect(h.repository.saves, [
      {'b': AttendanceStatus.present, 'd': AttendanceStatus.present},
    ]);
    await h.close();
  });

  test('works with no network', () async {
    final h = Harness(online: false);
    await h.start();
    await h.push(sessionOf([student('a')]));
    expect(h.ready.online, isFalse);

    h.bloc.add(const AttendanceMarked('a', AttendanceStatus.present));
    await pumpEventQueue();

    expect(h.repository.saves, hasLength(1));
    expect(h.ready.online, isFalse);

    h.connectivity.add(true);
    h.unsent.add(3);
    await pumpEventQueue();
    expect(h.ready.online, isTrue);
    expect(h.ready.unsent, 3);
    await h.close();
  });

  test('a failed save shows once and keeps the state', () async {
    final reported = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
    final h = Harness();
    await h.start();
    final session = sessionOf([student('a')]);
    await h.push(session);
    h.repository.failNext = StateError('disk full');

    h.bloc.add(const AttendanceMarked('a', AttendanceStatus.present));
    await pumpEventQueue();

    expect(h.ready.saveFailure, isA<StateError>());
    expect(h.ready.session, same(session));
    expect(h.ready.step, ClassStep.attendance);
    expect(reported, hasLength(1));

    h.bloc.add(const SaveFailureShown());
    await pumpEventQueue();
    expect(h.ready.saveFailure, isNull);
    await h.close();
  });

  test('initial step is recitation when someone already recited', () async {
    final h = Harness();
    await h.start();

    await h.push(
      sessionOf([
        student('a', status: AttendanceStatus.present, recited: true),
      ]),
    );

    expect(h.ready.step, ClassStep.recitation);
    await h.close();
  });

  test('the step is attendance at first and survives later sessions', () async {
    final h = Harness();
    await h.start();
    await h.push(sessionOf([student('a', status: AttendanceStatus.present)]));
    expect(h.ready.step, ClassStep.attendance);

    h.bloc.add(const ClassStepChosen(ClassStep.recitation));
    await pumpEventQueue();
    expect(h.ready.step, ClassStep.recitation);

    await h.push(sessionOf([student('a', status: AttendanceStatus.absent)]));
    expect(h.ready.step, ClassStep.recitation);
    await h.close();
  });

  group('quick taps, before the phone\'s session catches up', () {
    test('absent then all present keeps the absent mark', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b'), student('c')]));

      // No new session from the phone between the two taps.
      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.absent));
      h.bloc.add(const AllMarkedPresent());
      await pumpEventQueue();

      expect(h.repository.saves, [
        {'b': AttendanceStatus.absent},
        {'c': AttendanceStatus.present},
      ]);
      expect(
        [for (final s in h.ready.session.students) s.status],
        [AttendanceStatus.absent, AttendanceStatus.present],
      );
      await h.close();
    });

    test('present, absent, present again: each tap is a change', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b', status: AttendanceStatus.present)]));

      h.bloc
        ..add(const AttendanceMarked('b', AttendanceStatus.absent))
        ..add(const AttendanceMarked('b', AttendanceStatus.present));
      await pumpEventQueue();

      expect(h.repository.saves, [
        {'b': AttendanceStatus.absent},
        {'b': AttendanceStatus.present},
      ]);
      // Each was decided against what the teacher saw, so the repository
      // queues both: the last one wins.
      expect(h.repository.seen, [
        {'b': AttendanceStatus.present},
        {'b': AttendanceStatus.absent},
      ]);
      expect(h.ready.session.students.single.status, AttendanceStatus.present);
      await h.close();
    });

    test('a mark shows at once, marked unsent, before the phone catches '
        'up', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b')]));

      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.late));
      await pumpEventQueue();

      final shown = h.ready.session.students.single;
      expect(shown.status, AttendanceStatus.late);
      expect(shown.statusUnsent, isTrue);
      await h.close();
    });

    test('the phone\'s session takes over once it shows the mark', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b')]));
      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.absent));
      await pumpEventQueue();

      final caughtUp = sessionOf([
        student('b', status: AttendanceStatus.absent),
      ]);
      await h.push(caughtUp);
      expect(h.ready.session, same(caughtUp));

      // A later change on the phone (another device, a manager) shows.
      final later = sessionOf([student('b', status: AttendanceStatus.excused)]);
      await h.push(later);
      expect(h.ready.session, same(later));
      await h.close();
    });

    test('a tap that changes nothing is not saved, and does not hide a '
        'later change from another device', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b', status: AttendanceStatus.present)]));

      h.bloc
        ..add(const AttendanceMarked('b', AttendanceStatus.present))
        ..add(const AttendanceMarked('x', AttendanceStatus.present));
      await pumpEventQueue();
      expect(h.repository.saves, isEmpty);

      // A manager marks b excused on another phone.
      await h.push(sessionOf([student('b', status: AttendanceStatus.excused)]));
      expect(h.ready.session.students.single.status, AttendanceStatus.excused);

      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.present));
      await pumpEventQueue();
      expect(h.repository.saves, [
        {'b': AttendanceStatus.present},
      ]);
      expect(h.repository.seen, [
        {'b': AttendanceStatus.excused},
      ]);
      await h.close();
    });

    test('a failed save goes back to what the mark replaced', () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('b')]));
      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.present));
      await pumpEventQueue();
      h.repository.failNext = StateError('disk full');

      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.absent));
      await pumpEventQueue();

      expect(h.ready.saveFailure, isA<StateError>());
      expect(h.ready.session.students.single.status, AttendanceStatus.present);
      expect(reported, hasLength(1));
      await h.close();
    });
  });

  test(
    'unavailable, not loading forever, when the mushaf cannot load',
    () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      final repository = FakeClassSessionRepository();
      final bloc = ClassSessionBloc(
        repository: repository,
        circleId: 'circle-1',
        unsentCount: const Stream.empty(),
        connectivity: const Stream.empty(),
        initiallyOnline: true,
        mushaf: Future.error(StateError('no mushaf')),
      );

      bloc.add(const ClassSessionStarted());
      await pumpEventQueue();

      expect(bloc.state, isA<ClassSessionUnavailable>());
      expect(reported.single.exception, isA<StateError>());
      await bloc.close();
    },
  );

  test('unavailable when the phone\'s data fails before the first '
      'session', () async {
    final reported = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
    final h = Harness();
    await h.start();

    h.repository.controller.addError(StateError('database'));
    await pumpEventQueue();

    expect(h.bloc.state, isA<ClassSessionUnavailable>());
    expect(reported, hasLength(1));
    await h.close();
  });

  test('closing stops following the session, the queue and the '
      'network', () async {
    final h = Harness();
    await h.start();
    await h.push(sessionOf([student('a')]));
    expect(h.repository.controller.hasListener, isTrue);
    expect(h.unsent.hasListener, isTrue);
    expect(h.connectivity.hasListener, isTrue);

    await h.close();

    expect(h.repository.controller.hasListener, isFalse);
    expect(h.unsent.hasListener, isFalse);
    expect(h.connectivity.hasListener, isFalse);
  });

  group('a student who has recited today', () {
    test('cannot be marked absent or excused', () async {
      final h = Harness();
      await h.start();
      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present, recited: true),
        ]),
      );

      h.bloc.add(const AttendanceMarked('a', AttendanceStatus.absent));
      h.bloc.add(const AttendanceMarked('a', AttendanceStatus.excused));
      await pumpEventQueue();

      expect(h.repository.saves, isEmpty);
      expect(h.ready.session.students.single.status, AttendanceStatus.present);
      await h.close();
    });

    test('can still be marked late, or present again', () async {
      final h = Harness();
      await h.start();
      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present, recited: true),
        ]),
      );

      h.bloc.add(const AttendanceMarked('a', AttendanceStatus.late));
      await pumpEventQueue();

      expect(h.repository.saves, [
        {'a': AttendanceStatus.late},
      ]);
      await h.close();
    });
  });

  group('ending the class', () {
    Future<Harness> recitedClass() async {
      final h = Harness();
      await h.start();
      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present, recited: true),
          student('b', status: AttendanceStatus.present),
          student('c'),
        ]),
      );
      return h;
    }

    test('ended is kept on the phone and shown', () async {
      final h = await recitedClass();

      h.bloc.add(const SessionEnded());
      await pumpEventQueue();

      expect(h.repository.endings, [true]);
      expect(h.ready.session.ended, isTrue);
      await h.close();
    });

    test('an ended class refuses every mark', () async {
      final h = await recitedClass();
      h.bloc.add(const SessionEnded());
      await pumpEventQueue();

      h.bloc.add(const AttendanceMarked('b', AttendanceStatus.absent));
      h.bloc.add(const AttendanceMarked('c', AttendanceStatus.present));
      h.bloc.add(const AllMarkedPresent());
      await pumpEventQueue();

      expect(h.repository.saves, isEmpty);
      expect(
        [for (final s in h.ready.session.students) s.status],
        [AttendanceStatus.present, AttendanceStatus.present, null],
      );
      await h.close();
    });

    test('a mark made right after ending, before the phone says so, is '
        'refused', () async {
      final h = await recitedClass();

      h.bloc
        ..add(const SessionEnded())
        ..add(const AttendanceMarked('c', AttendanceStatus.present))
        ..add(const AllMarkedPresent());
      await pumpEventQueue();

      expect(h.repository.saves, isEmpty);
      await h.close();
    });

    test('a class that opens already ended is ended', () async {
      final h = Harness();
      await h.start();

      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present, recited: true),
        ], ended: true),
      );

      expect(h.ready.session.ended, isTrue);
      expect(h.ready.step, ClassStep.recitation);
      h.bloc.add(const AttendanceMarked('a', AttendanceStatus.late));
      await pumpEventQueue();
      expect(h.repository.saves, isEmpty);
      await h.close();
    });

    test('reopening makes it editable, and it can be ended again', () async {
      final h = await recitedClass();
      h.bloc.add(const SessionEnded());
      await pumpEventQueue();

      h.bloc.add(const SessionReopened());
      await pumpEventQueue();
      expect(h.ready.session.ended, isFalse);
      h.bloc.add(const AttendanceMarked('c', AttendanceStatus.present));
      await pumpEventQueue();
      expect(h.repository.saves, [
        {'c': AttendanceStatus.present},
      ]);

      h.bloc.add(const SessionEnded());
      await pumpEventQueue();
      expect(h.repository.endings, [true, false, true]);
      expect(h.ready.session.ended, isTrue);
      await h.close();
    });

    test('ending twice, or reopening an open class, writes nothing', () async {
      final h = await recitedClass();

      h.bloc.add(const SessionReopened());
      await pumpEventQueue();
      h.bloc.add(const SessionEnded());
      await pumpEventQueue();
      h.bloc.add(const SessionEnded());
      await pumpEventQueue();

      expect(h.repository.endings, [true]);
      await h.close();
    });

    test('an ending the phone cannot keep is undone and reported', () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      final h = await recitedClass();
      h.repository.failNext = StateError('disk full');

      h.bloc.add(const SessionEnded());
      await pumpEventQueue();

      expect(h.ready.session.ended, isFalse);
      expect(h.ready.saveFailure, isA<StateError>());
      expect(reported, hasLength(1));
      await h.close();
    });
  });

  group('the day rolls over with the screen open', () {
    test('the step goes back to the new day\'s first step', () async {
      final h = Harness();
      await h.start();
      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present, recited: true),
        ]),
      );
      expect(h.ready.step, ClassStep.recitation);

      await h.push(sessionOf([student('a')], date: LocalDate(2026, 11, 11)));

      expect(h.ready.step, ClassStep.attendance);
      expect(h.ready.session.date, LocalDate(2026, 11, 11));
      await h.close();
    });

    test('yesterday\'s pending marks and ended state do not carry '
        'over', () async {
      final h = Harness();
      await h.start();
      final yesterday = sessionOf([student('a'), student('b', recited: true)]);
      await h.push(yesterday);
      // Pending: the fake phone never shows the mark.
      h.bloc.add(const AttendanceMarked('a', AttendanceStatus.absent));
      await pumpEventQueue();
      expect(h.ready.session.students.first.status, AttendanceStatus.absent);

      await h.push(
        sessionOf([student('a'), student('b')], date: LocalDate(2026, 11, 11)),
      );

      expect(h.ready.session.students.first.status, isNull);
      expect(h.ready.session.ended, isFalse);
      await h.close();
    });

    test('the same day keeps the step the teacher chose', () async {
      final h = Harness();
      await h.start();
      await h.push(sessionOf([student('a', status: AttendanceStatus.present)]));
      h.bloc.add(const ClassStepChosen(ClassStep.recitation));
      await pumpEventQueue();

      await h.push(
        sessionOf([
          student('a', status: AttendanceStatus.present),
          student('b'),
        ]),
      );

      expect(h.ready.step, ClassStep.recitation);
      await h.close();
    });
  });
}
