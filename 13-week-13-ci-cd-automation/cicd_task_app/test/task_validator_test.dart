import 'package:cicd_task_app/domain/task_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validasi judul tugas', () {
    test('menerima judul valid dengan atau tanpa spasi tepi', () {
      expect(isValidTaskTitle('Bangun APK rilis'), isTrue);
      expect(isValidTaskTitle('  Cek artefak AAB  '), isTrue);
      expect(validateTaskTitle('Cek artefak AAB'), isNull);
    });

    test('menolak judul kosong atau hanya spasi', () {
      expect(isValidTaskTitle(''), isFalse);
      expect(isValidTaskTitle('   '), isFalse);
      expect(validateTaskTitle('   '), 'Judul tugas tidak boleh kosong.');
    });

    test('menolak judul melebihi 100 karakter dan menerima tepat 100 karakter',
        () {
      expect(isValidTaskTitle('a' * maxTaskTitleLength), isTrue);
      expect(isValidTaskTitle('a' * (maxTaskTitleLength + 1)), isFalse);
      expect(
        validateTaskTitle('a' * (maxTaskTitleLength + 1)),
        'Judul tugas maksimal $maxTaskTitleLength karakter.',
      );
    });
  });

  group('AppVersion semantic versioning', () {
    test('mem-parse format major.minor.patch+build dengan benar', () {
      final version = AppVersion.parse('1.2.0+15');

      expect(version.major, 1);
      expect(version.minor, 2);
      expect(version.patch, 0);
      expect(version.buildNumber, 15);
      expect(version.gitTag, 'v1.2.0');
      expect(version.toString(), '1.2.0+15');
    });

    test('menaikkan patch, minor, dan major beserta build number', () {
      final base = AppVersion.parse('1.0.0+1');

      expect(base.nextPatch().toString(), '1.0.1+2');
      expect(base.nextMinor().toString(), '1.1.0+2');
      expect(base.nextMinor().gitTag, 'v1.1.0');
      expect(base.nextMajor().toString(), '2.0.0+2');
    });

    test('melempar FormatException jika format versi tidak valid', () {
      expect(() => AppVersion.parse('1.0'), throwsFormatException);
      expect(() => AppVersion.parse('v1.0.0+1'), throwsFormatException);
    });
  });
}
