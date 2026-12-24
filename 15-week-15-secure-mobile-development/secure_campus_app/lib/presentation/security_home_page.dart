import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../security/pinned_dio_client.dart';
import '../security/screen_security.dart';
import '../security/session_manager.dart';

class SecurityHomePage extends StatefulWidget {
  const SecurityHomePage({
    super.key,
    required this.sessionManager,
    required this.screenSecurity,
    this.pinProbeOverride,
  });

  final SessionManager sessionManager;
  final ScreenSecurityController screenSecurity;
  final Future<String> Function()? pinProbeOverride;

  @override
  State<SecurityHomePage> createState() => _SecurityHomePageState();
}

class _SecurityHomePageState extends State<SecurityHomePage> {
  String _maskedToken = 'Tidak ada sesi aktif';
  bool _hasSession = false;
  bool _onboardingSeen = true;
  bool _flagSecureEnabled = false;
  String _statusMessage = 'Siap menjalankan verifikasi keamanan.';
  String _pinningResult = 'Belum diuji';
  bool _isTestingPin = false;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final active = await widget.sessionManager.hasActiveSession();
    final masked = await widget.sessionManager.readMaskedAccess();
    var onboarding = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      onboarding = prefs.getBool('onboarding_seen') ?? true;
      await prefs.setBool('onboarding_seen', onboarding);
      await prefs.setString('theme_preference', 'light');
    } catch (_) {
      // Abaikan jika dijalankan pada environment tanpa plugin SharedPreferences
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _hasSession = active;
      _maskedToken = masked;
      _onboardingSeen = onboarding;
    });
  }

  Future<void> _login() async {
    final masked = await widget.sessionManager.signInDemo();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasSession = true;
      _maskedToken = masked;
      _statusMessage =
          'Token disimpan aman di Android Keystore (FlutterSecureStorage).';
    });
  }

  Future<void> _refreshToken() async {
    try {
      final masked = await widget.sessionManager.refreshSession();
      if (!mounted) {
        return;
      }
      setState(() {
        _hasSession = true;
        _maskedToken = masked;
        _statusMessage = 'Rotasi access dan refresh token berhasil.';
      });
    } on SessionExpiredException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _hasSession = false;
        _maskedToken = 'Tidak ada sesi aktif';
        _statusMessage = error.message;
      });
    }
  }

  Future<void> _simulateRevoked401() async {
    try {
      await widget.sessionManager.refreshSession(simulateRevoked: true);
    } on SessionExpiredException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _hasSession = false;
        _maskedToken = 'Tidak ada sesi aktif';
        _statusMessage = error.message;
      });
    }
  }

  Future<void> _logout() async {
    await widget.sessionManager.logout();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasSession = false;
      _maskedToken = 'Tidak ada sesi aktif';
      _statusMessage = 'Logout berhasil. Seluruh token lokal telah dihapus.';
    });
  }

  Future<void> _toggleFlagSecure(bool enabled) async {
    final applied = await widget.screenSecurity.setFlagSecure(enabled);
    if (!mounted) {
      return;
    }
    setState(() {
      _flagSecureEnabled = applied;
      _statusMessage = applied
          ? 'FLAG_SECURE aktif: screenshot dan screen recording diblokir OS.'
          : 'FLAG_SECURE nonaktif.';
    });
  }

  Future<void> _testCertificatePinningRejection() async {
    setState(() {
      _isTestingPin = true;
      _pinningResult = 'Menguji penolakan sertifikat tidak dipin...';
    });

    String outcome;
    if (widget.pinProbeOverride != null) {
      outcome = await widget.pinProbeOverride!();
    } else {
      try {
        final dio = await loadAssetPinnedDio(baseUrl: 'https://example.com');
        await dio.get<String>('/');
        outcome =
            'PERINGATAN: Sertifikat tidak dipin tidak seharusnya diterima.';
      } on DioException catch (error) {
        outcome =
            'DITOLAK (Aman): Pinning menolak sertifikat asing (${error.type.name}).';
      } catch (error) {
        outcome = 'DITOLAK (Aman): ${error.runtimeType}';
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isTestingPin = false;
      _pinningResult = outcome;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = kReleaseMode ? 'Release' : 'Debug';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Campus'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                key: const Key('security-mode-chip'),
                label: Text('$mode | $appEnvironment'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Hardening Keamanan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text('API Endpoint: $apiBaseUrl (HTTPS wajib)'),
                    const Text('Backup Android: allowBackup=false'),
                    const Text('Cleartext HTTP: usesCleartextTraffic=false'),
                    Text(
                      'Preferensi non-sensitif (SharedPreferences): onboarding=$_onboardingSeen',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Secure Storage & Siklus Hidup Token',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Status sesi: ${_hasSession ? "Aktif" : "Kosong"}',
                      key: const Key('session-status-text'),
                    ),
                    Text(
                      'Token (disamarkan): $_maskedToken',
                      key: const Key('masked-token-text'),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          key: const Key('login-button'),
                          onPressed: _login,
                          child: const Text('Login Aman'),
                        ),
                        OutlinedButton(
                          key: const Key('refresh-button'),
                          onPressed: _refreshToken,
                          child: const Text('Rotasi Token'),
                        ),
                        OutlinedButton(
                          key: const Key('revoke-401-button'),
                          onPressed: _simulateRevoked401,
                          child: const Text('Uji 401'),
                        ),
                        TextButton(
                          key: const Key('logout-button'),
                          onPressed: _logout,
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_statusMessage, key: const Key('status-message-text')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Certificate Pinning & Perlindungan Layar',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      key: const Key('test-pinning-button'),
                      onPressed: _isTestingPin
                          ? null
                          : _testCertificatePinningRejection,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: const Text('Uji Penolakan Sertifikat Asing'),
                    ),
                    const SizedBox(height: 8),
                    Text(_pinningResult, key: const Key('pinning-result-text')),
                    const Divider(height: 20),
                    SwitchListTile(
                      key: const Key('flag-secure-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Aktifkan FLAG_SECURE (Anti-Screenshot)',
                      ),
                      subtitle: const Text(
                        'Melindungi layar sensitif dari tangkapan layar',
                      ),
                      value: _flagSecureEnabled,
                      onChanged: _toggleFlagSecure,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
