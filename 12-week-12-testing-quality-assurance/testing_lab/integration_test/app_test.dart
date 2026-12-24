import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:testing_lab/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'alur end-to-end validasi, tambah, tandai selesai, dan hapus tugas',
    (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 1. Verifikasi kondisi awal kosong
      expect(find.text('Daftar Tugas'), findsOneWidget);
      expect(find.text('Belum ada tugas.'), findsOneWidget);
      expect(find.text('0/0 selesai'), findsOneWidget);

      // 2. Uji masukan tidak valid (spasi saja)
      await tester.enterText(find.byKey(const Key('task-title-field')), '   ');
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();
      expect(find.text('Judul tugas tidak boleh kosong.'), findsOneWidget);

      // 3. Tambah tugas pertama
      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Baca materi',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();
      expect(find.text('Baca materi'), findsOneWidget);
      expect(find.text('0/1 selesai'), findsOneWidget);

      // 4. Tambah tugas kedua
      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Tulis integration test',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();
      expect(find.text('Tulis integration test'), findsOneWidget);
      expect(find.text('0/2 selesai'), findsOneWidget);

      // 5. Tandai tugas pertama sebagai selesai
      await tester.tap(find.byKey(const Key('task-checkbox-task-1')));
      await tester.pumpAndSettle();
      expect(find.text('1/2 selesai'), findsOneWidget);

      // 6. Hapus tugas kedua
      await tester.tap(find.byKey(const Key('delete-task-task-2')));
      await tester.pumpAndSettle();
      expect(find.text('Tulis integration test'), findsNothing);
      expect(find.text('Baca materi'), findsOneWidget);
      expect(find.text('1/1 selesai'), findsOneWidget);
    },
  );
}
