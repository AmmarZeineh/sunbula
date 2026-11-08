import 'dart:async';

/// Tells whoever listens that the server ended the session (a refresh was
/// refused), so the app can return to sign-in.
///
/// The API client reports to it ([notify]) and the auth feature listens
/// ([expired]); neither depends on the other.
class SessionExpiry {
  final StreamController<void> _expired = StreamController<void>.broadcast();

  /// One event each time the session ends.
  Stream<void> get expired => _expired.stream;

  void notify() => _expired.add(null);

  Future<void> dispose() => _expired.close();
}
