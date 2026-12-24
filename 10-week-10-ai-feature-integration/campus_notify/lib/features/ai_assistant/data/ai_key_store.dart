import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kEnvApiKey = String.fromEnvironment('GEMINI_API_KEY');
const kDefaultGeminiModel = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-3.5-flash-lite',
);

/// Menyimpan dan membaca API key AI secara aman di FlutterSecureStorage
/// dengan fallback baca dari --dart-define-from-file=.env (tanpa hardcode).
class AiKeyStore {
  const AiKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _apiKeyStorageKey = 'ai_api_key';

  Future<String?> readApiKey() async {
    final stored = await _storage.read(key: _apiKeyStorageKey);
    if (stored != null && stored.trim().isNotEmpty) {
      return stored.trim();
    }
    if (_kEnvApiKey.trim().isNotEmpty &&
        _kEnvApiKey.trim() != 'YOUR_GEMINI_API_KEY_HERE') {
      return _kEnvApiKey.trim();
    }
    return null;
  }

  Future<void> saveApiKey(String key) =>
      _storage.write(key: _apiKeyStorageKey, value: key.trim());

  Future<void> clearApiKey() => _storage.delete(key: _apiKeyStorageKey);
}
