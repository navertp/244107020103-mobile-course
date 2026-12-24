import 'package:flutter_test/flutter_test.dart';
import 'package:secure_campus_app/security/session_manager.dart';
import 'package:secure_campus_app/security/token_store.dart';

class FakeTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<void> save(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => _access;

  @override
  Future<String?> readRefresh() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

void main() {
  group('TokenStore dan SessionManager', () {
    test(
      'login menyimpan token dan hanya mengembalikan pratinjau tersamar',
      () async {
        final store = FakeTokenStore();
        final manager = SessionManager(store);

        final preview = await manager.signInDemo();

        expect(await store.readAccess(), isNotNull);
        expect(await store.readRefresh(), isNotNull);
        expect(preview, contains('***'));
        expect(preview, isNot(equals(await store.readAccess())));
      },
    );

    test('rotasi token mengganti access dan refresh token lama', () async {
      final store = FakeTokenStore();
      final manager = SessionManager(store);

      await manager.signInDemo();
      final firstAccess = await store.readAccess();
      final firstRefresh = await store.readRefresh();

      await manager.refreshSession();
      final secondAccess = await store.readAccess();
      final secondRefresh = await store.readRefresh();

      expect(secondAccess, isNot(equals(firstAccess)));
      expect(secondRefresh, isNot(equals(firstRefresh)));
    });

    test(
      'uji negatif 401 refresh dicabut menghapus seluruh token lokal',
      () async {
        final store = FakeTokenStore();
        final manager = SessionManager(store);

        await manager.signInDemo();
        await expectLater(
          manager.refreshSession(simulateRevoked: true),
          throwsA(isA<SessionExpiredException>()),
        );

        expect(await store.readAccess(), isNull);
        expect(await store.readRefresh(), isNull);
        expect(await manager.hasActiveSession(), isFalse);
      },
    );

    test('logout menghapus access dan refresh token', () async {
      final store = FakeTokenStore();
      await store.save('access', 'refresh');
      await store.clear();

      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });
  });
}
