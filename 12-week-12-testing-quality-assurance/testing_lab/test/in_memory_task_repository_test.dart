import 'package:flutter_test/flutter_test.dart';
import 'package:testing_lab/data/in_memory_task_repository.dart';
import 'package:testing_lab/domain/task.dart';

void main() {
  group('InMemoryTaskRepository', () {
    test(
      'mengembalikan daftar yang tidak dapat dimodifikasi langsung',
      () async {
        final repository = InMemoryTaskRepository(
          initialTasks: const [Task(id: 'task-1', title: 'Awal')],
        );

        final tasks = await repository.getTasks();
        expect(tasks, hasLength(1));
        expect(
          () => tasks.add(const Task(id: 'x', title: 'Mutasi')),
          throwsUnsupportedError,
        );
      },
    );

    test('menambah, menandai selesai, dan menghapus tugas', () async {
      final repository = InMemoryTaskRepository();

      final added = await repository.addTask('Kerjakan modul 12');
      expect(added.id, 'task-1');
      expect(added.title, 'Kerjakan modul 12');
      expect(added.isCompleted, isFalse);

      final toggled = await repository.toggleTask(added.id);
      expect(toggled.isCompleted, isTrue);

      await repository.deleteTask(added.id);
      expect(await repository.getTasks(), isEmpty);
    });

    test(
      'melempar StateError saat toggle atau delete id tidak ditemukan',
      () async {
        final repository = InMemoryTaskRepository();

        await expectLater(repository.toggleTask('tidak-ada'), throwsStateError);
        await expectLater(repository.deleteTask('tidak-ada'), throwsStateError);
      },
    );

    test('Task equality dan hashCode konsisten', () {
      const a = Task(id: '1', title: 'A', isCompleted: false);
      const b = Task(id: '1', title: 'A', isCompleted: false);
      final c = a.copyWith(isCompleted: true);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
