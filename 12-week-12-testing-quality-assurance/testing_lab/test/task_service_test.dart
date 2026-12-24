import 'package:flutter_test/flutter_test.dart';
import 'package:testing_lab/domain/task.dart';
import 'package:testing_lab/domain/task_service.dart';

import 'helpers/fake_task_repository.dart';

void main() {
  group('TaskService', () {
    test(
      'meneruskan data tugas dari repository saat loadTasks berhasil',
      () async {
        // Arrange
        const expectedTasks = [
          Task(id: '1', title: 'Baca materi'),
          Task(id: '2', title: 'Tulis unit test', isCompleted: true),
        ];
        final service = TaskService(
          FakeTaskRepository(initialTasks: expectedTasks),
        );

        // Act
        final result = await service.loadTasks();

        // Assert
        expect(result, expectedTasks);
      },
    );

    test(
      'meneruskan exception saat loadTasks gagal tanpa menjadi daftar kosong',
      () async {
        // Arrange
        final service = TaskService(
          FakeTaskRepository(loadError: Exception('Koneksi gagal')),
        );

        // Act & Assert
        await expectLater(service.loadTasks(), throwsA(isA<Exception>()));
      },
    );

    test('menyimpan tugas valid dengan spasi tepi dibersihkan', () async {
      // Arrange
      final repository = FakeTaskRepository();
      final service = TaskService(repository);

      // Act
      final created = await service.createTask('  Review kode  ');

      // Assert
      expect(created.title, 'Review kode');
      expect(created.isCompleted, isFalse);
      expect(repository.addCallCount, 1);
    });

    test(
      'menolak judul kosong atau spasi saja tanpa memanggil repository',
      () async {
        // Arrange
        final repository = FakeTaskRepository();
        final service = TaskService(repository);

        // Act & Assert
        await expectLater(
          service.createTask('   '),
          throwsA(
            isA<TaskValidationException>().having(
              (e) => e.toString(),
              'message',
              'Judul tugas tidak boleh kosong.',
            ),
          ),
        );
        expect(repository.addCallCount, 0);
      },
    );

    test(
      'menolak judul lebih dari 100 karakter tanpa memanggil repository',
      () async {
        // Arrange
        final repository = FakeTaskRepository();
        final service = TaskService(repository);

        // Act & Assert
        await expectLater(
          service.createTask('a' * 101),
          throwsA(isA<TaskValidationException>()),
        );
        expect(repository.addCallCount, 0);
      },
    );

    test('meneruskan error repository saat createTask gagal', () async {
      // Arrange
      final service = TaskService(
        FakeTaskRepository(addError: Exception('Disk penuh')),
      );

      // Act & Assert
      await expectLater(
        service.createTask('Simpan laporan'),
        throwsA(isA<Exception>()),
      );
    });

    test('mengubah status selesai melalui toggleTask', () async {
      // Arrange
      final repository = FakeTaskRepository(
        initialTasks: const [Task(id: 't1', title: 'Uji regresi')],
      );
      final service = TaskService(repository);

      // Act
      final toggled = await service.toggleTask('t1');

      // Assert
      expect(toggled.isCompleted, isTrue);
    });

    test('menghapus tugas melalui deleteTask', () async {
      // Arrange
      final repository = FakeTaskRepository(
        initialTasks: const [Task(id: 't1', title: 'Hapus tugas lama')],
      );
      final service = TaskService(repository);

      // Act
      await service.deleteTask('t1');
      final remaining = await service.loadTasks();

      // Assert
      expect(remaining, isEmpty);
    });

    test('menghitung jumlah tugas selesai dengan benar', () {
      // Arrange
      final service = TaskService(FakeTaskRepository());
      const tasks = [
        Task(id: '1', title: 'Satu', isCompleted: true),
        Task(id: '2', title: 'Dua', isCompleted: false),
        Task(id: '3', title: 'Tiga', isCompleted: true),
      ];

      // Act & Assert
      expect(service.countCompleted(const []), 0);
      expect(service.countCompleted(tasks), 2);
    });
  });
}
