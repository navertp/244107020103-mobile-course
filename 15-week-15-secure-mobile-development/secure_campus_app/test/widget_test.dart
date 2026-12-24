import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secure_campus_app/main.dart';
import 'package:secure_campus_app/security/screen_security.dart';
import 'package:secure_campus_app/security/session_manager.dart';
import 'package:secure_campus_app/security/token_store.dart';

class _FakeTokenStore implements TokenStore {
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

class _FakeScreenSecurity implements ScreenSecurityController {
  bool lastEnabled = false;

  @override
  Future<bool> setFlagSecure(bool enabled) async {
    lastEnabled = enabled;
    return enabled;
  }
}

void main() {
  group('SecureCampusApp Widget Tests', () {
    testWidgets(
      'login, uji 401 hapus sesi, uji pinning, dan toggle FLAG_SECURE',
      (tester) async {
        final store = _FakeTokenStore();
        final screenSecurity = _FakeScreenSecurity();

        await tester.pumpWidget(
          SecureCampusApp(
            sessionManager: SessionManager(store),
            screenSecurity: screenSecurity,
            pinProbeOverride: () async => 'DITOLAK (Aman): Pinning menolak sertifikat asing (connectionError).',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Secure Campus'), findsOneWidget);
        expect(find.text('Status sesi: Kosong'), findsOneWidget);

        await tester.tap(find.byKey(const Key('login-button')));
        await tester.pumpAndSettle();
        expect(find.text('Status sesi: Aktif'), findsOneWidget);
        expect(await store.readAccess(), isNotNull);

        await tester.tap(find.byKey(const Key('revoke-401-button')));
        await tester.pumpAndSettle();
        expect(find.text('Status sesi: Kosong'), findsOneWidget);
        expect(await store.readAccess(), isNull);

        final pinButton = find.byKey(const Key('test-pinning-button'));
        await tester.scrollUntilVisible(pinButton, 200);
        await tester.tap(pinButton);
        await tester.pumpAndSettle();
        expect(find.textContaining('DITOLAK (Aman)'), findsOneWidget);

        final flagSwitch = find.byKey(const Key('flag-secure-switch'));
        await tester.scrollUntilVisible(flagSwitch, 200);
        await tester.tap(flagSwitch);
        await tester.pumpAndSettle();
        expect(screenSecurity.lastEnabled, isTrue);
      },
    );
  });
}
