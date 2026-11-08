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
/// rule: sign-out is refused while records are unsent).
class SignOut {
  const SignOut(this._repository, {required this.unsentCount});

  final AuthRepository _repository;

  /// How many records wait in the outbox.
  final Future<int> Function() unsentCount;

  Future<SignOutResult> call() async {
    final unsent = await unsentCount();
    if (unsent > 0) {
      return SignOutResult.blocked(unsent: unsent);
    }
    await _repository.signOut();
    return const SignOutResult.signedOut();
  }
}
