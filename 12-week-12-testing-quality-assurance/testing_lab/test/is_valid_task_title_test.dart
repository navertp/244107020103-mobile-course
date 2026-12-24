import 'package:flutter_test/flutter_test.dart';
import 'package:testing_lab/is_valid_task_title.dart';

void main() {
  group('isValidTaskTitle', () {
    test('menerima judul yang berisi teks normal', () {
      // Arrange
      const input = 'Belajar Flutter';

      // Act
      final result = isValidTaskTitle(input);

      // Assert
      expect(result, isTrue);
    });

    test('menerima judul dengan spasi di awal dan akhir', () {
      // Arrange
      const input = '  Kerjakan pengujian unit  ';

      // Act
      final result = isValidTaskTitle(input);

      // Assert
      expect(result, isTrue);
    });

    test('menolak teks kosong atau hanya spasi', () {
      expect(isValidTaskTitle(''), isFalse);
      expect(isValidTaskTitle('   '), isFalse);
      expect(isValidTaskTitle('\t\n  '), isFalse);
    });

    test('menerima tepat batas maksimum 100 karakter setelah trim', () {
      // Arrange
      final input = ' ${'a' * maxTaskTitleLength} ';

      // Act
      final result = isValidTaskTitle(input);

      // Assert
      expect(result, isTrue);
    });

    test('menolak judul yang melebihi batas maksimum 100 karakter', () {
      // Arrange
      final input = 'a' * (maxTaskTitleLength + 1);

      // Act
      final result = isValidTaskTitle(input);

      // Assert
      expect(result, isFalse);
    });
  });

  group('validateTaskTitle', () {
    test('mengembalikan null untuk judul yang valid', () {
      expect(validateTaskTitle('Menulis test widget'), isNull);
    });

    test('mengembalikan pesan error saat input kosong atau hanya spasi', () {
      expect(validateTaskTitle(''), 'Judul tugas tidak boleh kosong.');
      expect(validateTaskTitle('   '), 'Judul tugas tidak boleh kosong.');
    });

    test('mengembalikan pesan error saat input lebih dari 100 karakter', () {
      final longTitle = 'x' * (maxTaskTitleLength + 1);
      expect(
        validateTaskTitle(longTitle),
        'Judul tugas maksimal $maxTaskTitleLength karakter.',
      );
    });
  });
}
