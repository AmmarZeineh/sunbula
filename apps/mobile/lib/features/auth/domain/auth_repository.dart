import 'auth_outcome.dart';
import 'profile.dart';

/// The account's session: the tokens and the profile cached with them.
abstract interface class AuthRepository {
  /// Signs in with [phone] as typed (the server normalizes it) and loads the
  /// profile. On failure nothing is kept.
  Future<AuthOutcome> signIn({required String phone, required String password});

  /// Redeems an invite: sets the account's first [password] and signs in.
  /// On failure nothing is kept.
  Future<AuthOutcome> redeemInvite({
    required String phone,
    required String code,
    required String password,
  });

  /// Whether a session is stored on the phone.
  Future<bool> hasSession();

  /// The profile saved at the last sign-in or [refreshProfile], or null.
  Future<Profile?> cachedProfile();

  /// Loads the profile from the server and saves it, unless the session
  /// changed (signed out, or signed in again) while it was loading.
  Future<AuthOutcome> refreshProfile();

  /// Names the account [fullName] (as typed; the server trims it) and saves
  /// the profile the server answers with, unless the session changed
  /// meanwhile.
  Future<AuthOutcome> rename(String fullName);

  /// Replaces the password. The server then ends every session of the
  /// account, this one included, so the phone signs in again with [next]
  /// to keep working; if that fails (offline), the session ends when its
  /// access expires and the person signs in with the new password. Succeeds
  /// with the saved profile.
  Future<AuthOutcome> changePassword({
    required String current,
    required String next,
  });

  /// Forgets the session on the phone, then tells the server (best effort:
  /// signing out works offline).
  Future<void> signOut();

  /// One event each time the server ends the session, such as a refused
  /// refresh. The session is already forgotten when it fires.
  Stream<void> get sessionEnded;
}
