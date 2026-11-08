import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/storage/token_store.dart';

void main() {
  const tokens = AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1');

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reads nothing before the first write', () async {
    expect(await SecureTokenStore().read(), isNull);
  });

  test('reads back the pair it wrote, across instances', () async {
    await SecureTokenStore().write(tokens);

    expect(await SecureTokenStore().read(), tokens);
  });

  test('a write replaces the whole pair', () async {
    final store = SecureTokenStore();
    await store.write(tokens);
    await store.write(
      const AuthTokens(accessToken: 'access-2', refreshToken: 'refresh-2'),
    );

    expect(
      await store.read(),
      const AuthTokens(accessToken: 'access-2', refreshToken: 'refresh-2'),
    );
  });

  test('clear forgets the pair', () async {
    final store = SecureTokenStore();
    await store.write(tokens);
    await store.clear();

    expect(await store.read(), isNull);
  });

  test('an unreadable stored value reads as signed out', () async {
    FlutterSecureStorage.setMockInitialValues({
      SecureTokenStore.storageKey: 'not json',
    });

    expect(await SecureTokenStore().read(), isNull);
  });

  group('replace', () {
    const next = AuthTokens(accessToken: 'access-2', refreshToken: 'refresh-2');

    test('writes the new pair over the expected one', () async {
      final store = SecureTokenStore();
      await store.write(tokens);

      expect(await store.replace(tokens, next), isTrue);
      expect(await store.read(), next);
    });

    test('does nothing once signed out', () async {
      final store = SecureTokenStore();
      await store.write(tokens);
      await store.clear();

      expect(await store.replace(tokens, next), isFalse);
      expect(await store.read(), isNull);
    });

    test('does nothing when another pair was written meanwhile', () async {
      const other = AuthTokens(accessToken: 'other', refreshToken: 'other-r');
      final store = SecureTokenStore();
      await store.write(other);

      expect(await store.replace(tokens, next), isFalse);
      expect(await store.read(), other);
    });

    test(
      'with no new pair, clears only while the expected one is stored',
      () async {
        const other = AuthTokens(accessToken: 'other', refreshToken: 'other-r');
        final store = SecureTokenStore();
        await store.write(other);

        expect(await store.replace(tokens, null), isFalse);
        expect(await store.read(), other);

        expect(await store.replace(other, null), isTrue);
        expect(await store.read(), isNull);
      },
    );

    test('a clear issued during a replace wins', () async {
      final store = SecureTokenStore();
      await store.write(tokens);

      final replacing = store.replace(tokens, next);
      final clearing = store.clear();
      await Future.wait<Object?>([replacing, clearing]);

      expect(await store.read(), isNull);
    });
  });
}
