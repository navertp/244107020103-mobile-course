import 'package:campus_notify_beta/core/log_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogSanitizer', () {
    test('menyamarkan email, token Bearer, api_key, dan query URL privat', () {
      const rawLog =
          'Gagal sync user=mahasiswa@polinema.ac.id Bearer eyJhbGciOiJIUzI1NiJ9 '
          'api_key=AIzaSySecret123 https://api.kampus.id/v1/profile?token=abc&nim=244107020103';

      final sanitized = LogSanitizer.sanitizeText(rawLog);

      expect(sanitized, isNot(contains('mahasiswa@polinema.ac.id')));
      expect(sanitized, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(sanitized, isNot(contains('AIzaSySecret123')));
      expect(sanitized, isNot(contains('token=abc')));
      expect(sanitized, contains('[REDACTED_EMAIL]'));
      expect(sanitized, contains('Bearer [REDACTED_TOKEN]'));
      expect(sanitized, contains('api_key=[REDACTED_SECRET]'));
      expect(
        sanitized,
        contains('https://api.kampus.id/v1/profile?[REDACTED_QUERY]'),
      );
    });

    test(
      'menghapus parameter Analytics sensitif dan menyamarkan nilai tersisa',
      () {
        final cleaned = LogSanitizer.sanitizeAnalyticsParams(<String, Object>{
          'screen_name': 'home',
          'email': 'tester@example.com',
          'token': 'secret-token',
          'uid': 'user-12345',
          'note': 'kontak admin@kampus.ac.id',
        });

        expect(cleaned.containsKey('email'), isFalse);
        expect(cleaned.containsKey('token'), isFalse);
        expect(cleaned.containsKey('uid'), isFalse);
        expect(cleaned['screen_name'], 'home');
        expect(cleaned['note'], 'kontak [REDACTED_EMAIL]');
      },
    );
  });
}
