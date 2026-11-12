import 'dart:async';

/// The account the phone works for now: the signed-in one, or none.
///
/// Queued records and cached data belong to one account, so the outbox and
/// the cache read the account here, and the sync engine only sends this
/// account's records. The session (the auth feature) sets it; it is null
/// while signed out and while the session is being restored.
class SignedInAccount {
  String? _id;
  final StreamController<String?> _changes =
      StreamController<String?>.broadcast();

  /// The signed-in account's id, or null.
  String? get id => _id;

  /// The new id, each time it changes.
  Stream<String?> get changes => _changes.stream;

  void set(String? id) {
    if (id == _id) {
      return;
    }
    _id = id;
    _changes.add(id);
  }
}
