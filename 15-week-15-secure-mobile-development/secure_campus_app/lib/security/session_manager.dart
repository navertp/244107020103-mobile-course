import 'log_redactor.dart';
import 'token_store.dart';

class SessionExpiredException implements Exception {
  const SessionExpiredException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SessionManager {
  SessionManager(this._tokenStore);

  final TokenStore _tokenStore;
  int _rotationCounter = 1;

  Future<String> signInDemo() async {
    final access = 'acc_demo_short_${_rotationCounter}_9f2a';
    final refresh = 'ref_demo_rot_${_rotationCounter}_7c4e';
    _rotationCounter++;
    await _tokenStore.save(access, refresh);
    safeLogEvent('Sesi login tersimpan dengan token=$access');
    return LogRedactor.maskTokenPreview(access);
  }

  Future<String> readMaskedAccess() async {
    final token = await _tokenStore.readAccess();
    return LogRedactor.maskTokenPreview(token);
  }

  Future<bool> hasActiveSession() async {
    final access = await _tokenStore.readAccess();
    return access != null && access.isNotEmpty;
  }

  Future<String> refreshSession({bool simulateRevoked = false}) async {
    final currentRefresh = await _tokenStore.readRefresh();
    if (currentRefresh == null || currentRefresh.isEmpty || simulateRevoked) {
      await _tokenStore.clear();
      safeLogEvent('Refresh ditolak (401); token lokal dibersihkan');
      throw const SessionExpiredException(
        'Sesi kedaluwarsa atau dicabut (401). Token lokal telah dihapus.',
      );
    }

    final nextAccess = 'acc_demo_short_${_rotationCounter}_b81d';
    final nextRefresh = 'ref_demo_rot_${_rotationCounter}_e53a';
    _rotationCounter++;
    await _tokenStore.save(nextAccess, nextRefresh);
    safeLogEvent('Rotasi token berhasil');
    return LogRedactor.maskTokenPreview(nextAccess);
  }

  Future<void> logout() async {
    await _tokenStore.clear();
    safeLogEvent('Logout selesai; seluruh token lokal telah dihapus');
  }
}
