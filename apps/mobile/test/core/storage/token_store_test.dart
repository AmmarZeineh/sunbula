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
}
