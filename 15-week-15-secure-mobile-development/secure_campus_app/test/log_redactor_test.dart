import 'package:flutter_test/flutter_test.dart';
import 'package:secure_campus_app/security/log_redactor.dart';

void main() {
  group('LogRedactor', () {
    test('menyamarkan JWT, Bearer, email, secret, dan query URL', () {
      const sample =
          'Auth gagal user=mhs@polinema.ac.id Bearer abc123token '
          'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.signature123 '
          'password=rahasia https://staging.example.ac.id/me?token=xyz';

      final redacted = LogRedactor.redact(sample);

      expect(redacted, isNot(contains('mhs@polinema.ac.id')));
      expect(redacted, isNot(contains('abc123token')));
      expect(redacted, isNot(contains('signature123')));
      expect(redacted, isNot(contains('rahasia')));
      expect(redacted, isNot(contains('token=xyz')));
      expect(redacted, contains('[REDACTED_EMAIL]'));
      expect(redacted, contains('[REDACTED_JWT]'));
      expect(redacted, contains('password=[REDACTED_SECRET]'));
    });

    test('maskTokenPreview tidak pernah menampilkan token penuh', () {
      expect(LogRedactor.maskTokenPreview(null), 'Tidak ada sesi aktif');
      expect(LogRedactor.maskTokenPreview('short'), '****');
      expect(
        LogRedactor.maskTokenPreview('acc_demo_short_1_9f2a'),
        'acc_***9f2a',
      );
    });
  });
}
