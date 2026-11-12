import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/features/auth/domain/auth_outcome.dart';
import 'package:sunbula/features/auth/domain/auth_repository.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/auth/domain/sign_out.dart';

import '../../../core/sync/sync_harness.dart';
import '../../../helpers/fake_http_adapter.dart';

/// Signed in as `acc-1`; [signOut] only notes that it ran.
class FakeAuthRepository implements AuthRepository {
  bool signedOut = false;

  @override
  Future<Profile?> cachedProfile() async => const Profile(
    accountId: 'acc-1',
    phone: '+963944123456',
    fullName: null,
    roles: [],
  );

  @override
  Future<void> signOut() async => signedOut = true;

  @override
  Future<bool> hasSession() async => !signedOut;

  @override
  Future<AuthOutcome> refreshProfile() => throw UnimplementedError();

  @override
  Future<AuthOutcome> signIn({
    required String phone,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AuthOutcome> redeemInvite({
    required String phone,
    required String code,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AuthOutcome> rename(String fullName) => throw UnimplementedError();

  @override
  Future<AuthOutcome> changePassword({
    required String current,
    required String next,
  }) => throw UnimplementedError();

  @override
  Stream<void> get sessionEnded => const Stream.empty();
}

void main() {
  late SyncHarness h;
  late FakeAuthRepository auth;
  late SignOut signOut;

  setUp(() {
    h = SyncHarness();
    auth = FakeAuthRepository();
    signOut = SignOut(
      auth,
      unsentCount: h.outbox.unsentCount,
      clearAccountData: h.cache.clearAccount,
    );
  });
  tearDown(() => h.close());

  test('sign out refused while a record waits to be sent', () async {
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'ABSENT'),
      ]),
    );

    final result = await signOut();

    expect(result, isA<SignOutBlocked>());
    expect((result as SignOutBlocked).unsent, 2);
    expect(auth.signedOut, isFalse);
  });

  test('a refused sign-out keeps the notifications', () async {
    var before = 0;
    final guarded = SignOut(
      auth,
      unsentCount: h.outbox.unsentCount,
      clearAccountData: h.cache.clearAccount,
      beforeSignOut: () async => before++,
    );
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-1', 'student-1', 'PRESENT')]),
    );

    expect(await guarded(), isA<SignOutBlocked>());
    expect(before, 0);
  });

  test('sign out refused while a failed item exists', () async {
    h.server.script.add(FakeReply.error(400, 'RECORDED_AT_IN_FUTURE'));
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.engine.drain();
    expect(await h.outbox.watchFailed().first, hasLength(1));

    final result = await signOut();

    expect(result, isA<SignOutBlocked>());
    expect((result as SignOutBlocked).unsent, 1);
    expect(auth.signedOut, isFalse);
  });

  test('sign out clears the account\'s cache', () async {
    final fetched = DateTime.utc(2026, 11, 10, 5);
    final today = LocalDate(2026, 11, 10);
    for (final accountId in ['acc-1', 'acc-2']) {
      await h.cache.saveCircle(
        accountId,
        CircleSnapshot(
          circleId: circleId,
          date: today,
          students: [
            {'id': 'student-1'},
          ],
          progress: {
            'student-1': {'memorizedWords': 3},
          },
          recitations: {
            'student-1': [recitationReply(id: 'rec-1', studentId: 'student-1')],
          },
          sheet: {'date': '$today', 'scheduled': true, 'students': []},
        ),
        fetchedAt: fetched,
      );
    }

    final result = await signOut();

    expect(result, isA<SignedOut>());
    expect(auth.signedOut, isTrue);
    expect(await h.cache.watchStudents('acc-1', circleId).first, isNull);
    expect(await h.cache.watchProgress('acc-1', 'student-1').first, isNull);
    expect(await h.cache.watchRecitations('acc-1', 'student-1').first, isNull);
    expect(await h.cache.watchSheet('acc-1', circleId, today).first, isNull);
    // Another account's data on the phone is not this sign-out's.
    expect(await h.cache.watchStudents('acc-2', circleId).first, isNotNull);
  });

  test('fetching is halted before the session ends and resumed after the '
      'cache is cleared', () async {
    final log = <String>[];
    final ordered = SignOut(
      _LoggingAuth(auth, log),
      unsentCount: h.outbox.unsentCount,
      clearAccountData: (id) async => log.add('clear $id'),
      beforeSignOut: () async => log.add('before'),
      haltFetching: () => log.add('halt'),
      resumeFetching: () => log.add('resume'),
    );

    expect(await ordered(), isA<SignedOut>());
    expect(log, ['before', 'halt', 'sign out', 'clear acc-1', 'resume']);
  });

  test('a cache that cannot be cleared is reported; sign-out still '
      'finishes', () async {
    final reported = <Object>[];
    var resumed = false;
    final failing = SignOut(
      auth,
      unsentCount: h.outbox.unsentCount,
      clearAccountData: (_) async => throw StateError('disk full'),
      resumeFetching: () => resumed = true,
      reportError: (error, _) => reported.add(error),
    );

    expect(await failing(), isA<SignedOut>());
    expect(auth.signedOut, isTrue);
    expect(reported, [isA<StateError>()]);
    expect(resumed, isTrue);
  });

  test('fetching resumes when ending the session fails', () async {
    final log = <String>[];
    final failing = SignOut(
      _FailingSignOutAuth(),
      unsentCount: h.outbox.unsentCount,
      clearAccountData: (id) async => log.add('clear $id'),
      beforeSignOut: () async => log.add('before'),
      haltFetching: () => log.add('halt'),
      resumeFetching: () => log.add('resume'),
    );

    await expectLater(failing(), throwsA(isA<StateError>()));
    expect(log, ['before', 'halt', 'resume']);
  });
}

/// [inner], noting when the session ends in [log].
class _LoggingAuth extends FakeAuthRepository {
  _LoggingAuth(this.inner, this.log);

  final FakeAuthRepository inner;
  final List<String> log;

  @override
  Future<void> signOut() async {
    log.add('sign out');
    await inner.signOut();
  }
}

/// Its session cannot be ended (a keystore that failed).
class _FailingSignOutAuth extends FakeAuthRepository {
  @override
  Future<void> signOut() async => throw StateError('keystore');
}
