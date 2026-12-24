import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_lab/domain/task.dart';
import 'package:testing_lab/domain/task_service.dart';
import 'package:testing_lab/presentation/task_page.dart';

import 'helpers/fake_task_repository.dart';

void main() {
  Widget buildSubject(FakeTaskRepository repository) {
    return MaterialApp(home: TaskPage(service: TaskService(repository)));
  }

  group('TaskPage Widget Tests', () {
    testWidgets(
      'menampilkan judul halaman dan empty state saat belum ada tugas',
      (tester) async {
        final repository = FakeTaskRepository();

        await tester.pumpWidget(buildSubject(repository));
        await tester.pumpAndSettle();

        expect(find.text('Daftar Tugas'), findsOneWidget);
        expect(find.text('0/0 selesai'), findsOneWidget);
        expect(find.byKey(const Key('empty-state')), findsOneWidget);
        expect(find.text('Belum ada tugas.'), findsOneWidget);
      },
    );

    testWidgets(
      'menampilkan indikator loading lalu daftar tugas setelah selesai dimuat',
      (tester) async {
        final completer = Completer<List<Task>>();
        final repository = FakeTaskRepository(loadCompleter: completer);

        await tester.pumpWidget(buildSubject(repository));

        expect(find.byKey(const Key('loading-indicator')), findsOneWidget);
        expect(find.text('Memuat daftar tugas...'), findsOneWidget);

        completer.complete(const [Task(id: 't1', title: 'Baca materi')]);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('loading-indicator')), findsNothing);
        expect(find.text('Baca materi'), findsOneWidget);
        expect(find.text('0/1 selesai'), findsOneWidget);
      },
    );

    testWidgets(
      'menampilkan pesan error dan berhasil memuat ulang saat Coba lagi ditekan',
      (tester) async {
        final repository = FakeTaskRepository(
          loadError: Exception('Server tidak dapat dihubungi'),
        );

        await tester.pumpWidget(buildSubject(repository));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('error-message')), findsOneWidget);
        expect(find.textContaining('Gagal memuat tugas'), findsOneWidget);
        expect(find.byKey(const Key('retry-button')), findsOneWidget);

        // Pulihkan sumber data lalu tekan Coba lagi
        repository.loadError = null;
        await repository.addTask('Tugas setelah retry');

        await tester.tap(find.byKey(const Key('retry-button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('error-message')), findsNothing);
        expect(find.text('Tugas setelah retry'), findsOneWidget);
      },
    );

    testWidgets(
      'menampilkan pesan validasi saat input kosong atau hanya spasi',
      (tester) async {
        final repository = FakeTaskRepository();

        await tester.pumpWidget(buildSubject(repository));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('task-title-field')),
          '   ',
        );
        await tester.tap(find.byKey(const Key('save-task-button')));
        await tester.pumpAndSettle();

        expect(find.text('Judul tugas tidak boleh kosong.'), findsOneWidget);
        expect(repository.addCallCount, 0);
        expect(find.byKey(const Key('empty-state')), findsOneWidget);
      },
    );

    testWidgets('menambahkan tugas valid dan mengosongkan kolom input', (
      tester,
    ) async {
      final repository = FakeTaskRepository();

      await tester.pumpWidget(buildSubject(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Baca materi',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Baca materi'), findsOneWidget);
      expect(find.text('0/1 selesai'), findsOneWidget);
      expect(find.byKey(const Key('empty-state')), findsNothing);

      final textField = tester.widget<TextField>(
        find.byKey(const Key('task-title-field')),
      );
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets('menandai tugas selesai dan menghapus tugas dari daftar', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        initialTasks: const [Task(id: 'fake-1', title: 'Tulis widget test')],
      );

      await tester.pumpWidget(buildSubject(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('task-checkbox-fake-1')));
      await tester.pumpAndSettle();
      expect(find.text('1/1 selesai'), findsOneWidget);

      await tester.tap(find.byKey(const Key('delete-task-fake-1')));
      await tester.pumpAndSettle();
      expect(find.text('Tulis widget test'), findsNothing);
      expect(find.byKey(const Key('empty-state')), findsOneWidget);
      expect(find.text('0/0 selesai'), findsOneWidget);
    });

    testWidgets('menampilkan banner error ketika penyimpanan tugas gagal', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        addError: Exception('Penyimpanan penuh'),
      );

      await tester.pumpWidget(buildSubject(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Tugas gagal',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('action-error-banner')), findsOneWidget);
      expect(find.textContaining('Gagal menyimpan tugas'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('action-error-banner')), findsNothing);
    });

    testWidgets('menampilkan banner error ketika toggle atau delete gagal', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        initialTasks: const [Task(id: 'fake-1', title: 'Tugas terkunci')],
        toggleError: Exception('Gagal update'),
        deleteError: Exception('Gagal hapus'),
      );

      await tester.pumpWidget(buildSubject(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('task-checkbox-fake-1')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Gagal memperbarui status tugas'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('delete-task-fake-1')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Gagal menghapus tugas'), findsOneWidget);
    });
  });
}
