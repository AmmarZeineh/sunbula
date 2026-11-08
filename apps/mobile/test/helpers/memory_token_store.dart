import 'package:sunbula/core/storage/token_store.dart';

/// A [TokenStore] in memory that logs every write and clear into [log].
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore(this.tokens, {List<String>? log}) : log = log ?? [];

  AuthTokens? tokens;
  final List<String> log;

  /// When set, [write] throws it (a keystore failure).
  Object? writeError;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> write(AuthTokens t) async {
    if (writeError case final error?) {
      throw error;
    }
    log.add('store.write ${t.accessToken}');
    tokens = t;
  }

  @override
  Future<bool> replace(AuthTokens expected, AuthTokens? next) async {
    if (tokens != expected) {
      return false;
    }
    if (next == null) {
      await clear();
    } else {
      await write(next);
    }
    return true;
  }

  @override
  Future<void> clear() async {
    log.add('store.clear');
    tokens = null;
  }
}
