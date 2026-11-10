import 'dart:async';

/// Tells whoever listens that the session works: a call made with the
/// access token was answered with success.
///
/// The API client reports to it ([notify]) and the sync engine listens
/// ([confirmed]), so a queue that a refused call paused goes on once the
/// session turns out to hold; neither depends on the other.
class SessionAlive {
  final StreamController<void> _confirmed = StreamController<void>.broadcast();

  /// One event per successful call made with the access token.
  Stream<void> get confirmed => _confirmed.stream;

  void notify() => _confirmed.add(null);

  Future<void> dispose() => _confirmed.close();
}
