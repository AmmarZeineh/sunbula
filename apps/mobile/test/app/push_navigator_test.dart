import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/push_navigator.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/notifications/domain/push_target.dart';

import 'router_test.dart' show signedInWith;

/// A session whose states the test sets.
class _Session implements StateStreamable<AuthState> {
  _Session(this._state);

  final StreamController<AuthState> _states =
      StreamController<AuthState>.broadcast(sync: true);
  AuthState _state;

  set current(AuthState state) {
    _state = state;
    _states.add(state);
  }

  @override
  AuthState get state => _state;

  @override
  Stream<AuthState> get stream => _states.stream;
}

const guardian = GuardianRole(studentId: 's-1', studentName: 'عمر');

void main() {
  const recitation = RecitationRecorded('s-1', recitationId: 'r-1');
  late StreamController<PushTarget> taps;
  late List<String> opened;

  setUp(() {
    taps = StreamController<PushTarget>(sync: true);
    opened = [];
  });

  PushNavigator navigator(_Session session) =>
      PushNavigator(taps: taps.stream, auth: session, go: opened.add);

  test('push RECITATION_RECORDED opens recitation detail', () {
    navigator(_Session(signedInWith(const [guardian])));
    taps.add(recitation);
    taps.add(const AbsenceRecorded('s-1', sessionId: 'ses-1'));

    expect(opened, [
      '/home/student/s-1/recitation/r-1',
      '/home/student/s-1/attendance',
    ]);
  });

  test('a tap that launched the app opens once the session is ready', () {
    final session = _Session(const AuthRestoring());
    navigator(session);
    taps.add(recitation);
    expect(opened, isEmpty);

    session.current = signedInWith(const [guardian]);
    expect(opened, ['/home/student/s-1/recitation/r-1']);

    session.current = signedInWith(const [guardian]);
    expect(opened, hasLength(1), reason: 'opened once');
  });

  test('a guardian who must sign in first lands on the notification', () {
    final session = _Session(const AuthSignedOut());
    navigator(session);
    taps.add(recitation);

    session.current = signedInWith(const [guardian]);
    expect(opened, ['/home/student/s-1/recitation/r-1']);
  });

  test('a held tap waits for a role to be chosen', () {
    const teacher = TeacherRole(
      circleId: 'c',
      circleName: 'حلقة الفجر',
      mosqueId: 'm',
      mosqueName: 'مسجد النور',
    );
    final session = _Session(const AuthRestoring());
    navigator(session);
    taps.add(recitation);

    final choosing = signedInWith(const [guardian, teacher]);
    session.current = AuthSignedIn(
      profile: choosing.profile,
      roles: choosing.roles,
    );
    expect(opened, isEmpty);

    session.current = signedInWith(const [guardian, teacher], chosen: true);
    expect(opened, ['/home/student/s-1/recitation/r-1']);
  });

  test('a held tap is dropped when the signed-in session ends', () {
    final session = _Session(signedInWith(const [guardian]));
    navigator(session);
    // Signed in, but no role chosen: held.
    final choosing = signedInWith(const [guardian]);
    session.current = AuthSignedIn(
      profile: choosing.profile,
      roles: choosing.roles,
    );
    taps.add(recitation);
    session.current = const AuthSignedOut();
    session.current = signedInWith(const [guardian]);

    expect(opened, isEmpty);
  });

  test('ids are escaped in the location', () {
    navigator(_Session(signedInWith(const [guardian])));
    taps.add(const RecitationRecorded('s/1', recitationId: 'r?1'));
    expect(opened, ['/home/student/s%2F1/recitation/r%3F1']);
  });
}
