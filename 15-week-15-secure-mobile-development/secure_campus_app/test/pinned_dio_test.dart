import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secure_campus_app/config/app_config.dart';
import 'package:secure_campus_app/security/pinned_dio_client.dart';

void main() {
  group('Keamanan API dan Certificate Pinning', () {
    test('menolak URL cleartext HTTP dan menerima HTTPS valid', () {
      expect(
        () => enforceHttpsUri('http://staging.example.ac.id'),
        throwsArgumentError,
      );
      expect(() => enforceHttpsUri('not-a-url'), throwsArgumentError);

      final uri = enforceHttpsUri('https://staging.example.ac.id');
      expect(uri.scheme, 'https');
      expect(uri.host, 'staging.example.ac.id');
    });

    test(
      'buildPinnedDio memuat aset PEM CA dan mengonfigurasi baseUrl HTTPS',
      () {
        final pemBytes = File('assets/certs/api_ca.pem').readAsBytesSync();
        final dio = buildPinnedDio(
          pemBytes,
          baseUrl: 'https://staging.example.ac.id',
        );

        expect(dio.options.baseUrl, 'https://staging.example.ac.id');
        expect(pemBytes, isNotEmpty);
      },
    );
  });
}
