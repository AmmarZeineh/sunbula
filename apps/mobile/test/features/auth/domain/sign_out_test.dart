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
}
