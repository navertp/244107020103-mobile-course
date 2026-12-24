import 'package:cicd_task_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CicdTaskApp Widget Tests', () {
    testWidgets('menampilkan judul, versi, env, dan checklist awal', (
      tester,
    ) async {
      await tester.pumpWidget(const CicdTaskApp());
      await tester.pumpAndSettle();

      expect(find.text('CI/CD Task Board'), findsOneWidget);
      expect(find.byKey(const Key('version-label')), findsOneWidget);
      expect(find.byKey(const Key('env-label')), findsOneWidget);
      expect(find.text('0/2 selesai'), findsOneWidget);
    });

    testWidgets('menampilkan pesan validasi untuk input kosong', (
      tester,
    ) async {
      await tester.pumpWidget(const CicdTaskApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('task-title-field')), '   ');
      await tester.tap(find.byKey(const Key('add-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Judul tugas tidak boleh kosong.'), findsOneWidget);
    });

    testWidgets('menambah, menandai selesai, dan menghapus checklist', (
      tester,
    ) async {
      await tester.pumpWidget(const CicdTaskApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Unggah artefak APK dan AAB',
      );
      await tester.tap(find.byKey(const Key('add-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Unggah artefak APK dan AAB'), findsOneWidget);
      expect(find.text('0/3 selesai'), findsOneWidget);

      await tester.tap(find.byKey(const Key('task-checkbox-3')));
      await tester.pumpAndSettle();
      expect(find.text('1/3 selesai'), findsOneWidget);

      await tester.tap(find.byKey(const Key('delete-task-3')));
      await tester.pumpAndSettle();
      expect(find.text('Unggah artefak APK dan AAB'), findsNothing);
      expect(find.text('0/2 selesai'), findsOneWidget);
    });
  });
}
