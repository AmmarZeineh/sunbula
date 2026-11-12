import 'auth_repository.dart';

/// The result of [SignOut].
sealed class SignOutResult {
  const SignOutResult();

  const factory SignOutResult.signedOut() = SignedOut;

  const factory SignOutResult.blocked({required int unsent}) = SignOutBlocked;
}

final class SignedOut extends SignOutResult {
  const SignedOut();
}

/// Refused: [unsent] records are still waiting on the phone. The session is
/// kept, because the queue belongs to the signed-in account.
final class SignOutBlocked extends SignOutResult {
  const SignOutBlocked({required this.unsent});

  final int unsent;
}

/// Signs out, unless records recorded on this phone are still unsent (owner
/// rule: sign-out is refused while records are unsent). Records the server
/// refused count as unsent: they wait for a retry, never to be dropped.
///
/// Once signed out, what was cached for the account goes too. Fetching for
/// the account is halted first, so nothing it fetched lands after the clear.
/// A clear that fails is reported and does not stop the sign-out: the next
/// launch purges what any account but the signed-in one left behind.
class SignOut {
  const SignOut(
    this._repository, {
    required this.unsentCount,
    required this.clearAccountData,
    this.beforeSignOut = _nothingAsync,
    this.haltFetching = _nothing,
    this.resumeFetching = _nothing,
    this.reportError = _ignore,
  });

  final AuthRepository _repository;

  /// How many records wait in the outbox, refused ones included.
  final Future<int> Function() unsentCount;

  /// Removes what the phone keeps for the account [accountId] (its offline
  /// cache).
  final Future<void> Function(String accountId) clearAccountData;

  /// Runs once the sign-out is allowed, while the session still works:
  /// what must tell the server first (this phone stops getting the
  /// account's notifications). It must not throw, and must not wait long.
  final Future<void> Function() beforeSignOut;

  /// Stops background fetching from writing for the account (the offline
  /// prefetch), until [resumeFetching].
  final void Function() haltFetching;

  /// Lets background fetching write again. Run once the session is gone, so
  /// a fetch started after it fails before writing anything.
  final void Function() resumeFetching;

  /// Reports an error the sign-out survived.
  final void Function(Object error, StackTrace stack) reportError;

  Future<SignOutResult> call() async {
    final unsent = await unsentCount();
    if (unsent > 0) {
      return SignOutResult.blocked(unsent: unsent);
    }
    final accountId = (await _repository.cachedProfile())?.accountId;
    await beforeSignOut();
    haltFetching();
    try {
      await _repository.signOut();
      if (accountId != null) {
        try {
          await clearAccountData(accountId);
        } catch (error, stack) {
          // Signed out all the same; the next launch purges it.
          reportError(error, stack);
        }
      }
    } finally {
      resumeFetching();
    }
    return const SignOutResult.signedOut();
  }

  static void _nothing() {}

  static Future<void> _nothingAsync() async {}

  static void _ignore(Object error, StackTrace stack) {}
}
