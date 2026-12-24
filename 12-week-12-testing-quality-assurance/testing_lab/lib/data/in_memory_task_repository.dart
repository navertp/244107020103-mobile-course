import '../domain/task.dart';
import '../domain/task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({List<Task> initialTasks = const []})
    : _tasks = List<Task>.from(initialTasks),
      _nextId = initialTasks.length + 1;

  final List<Task> _tasks;
  int _nextId;

  @override
  Future<List<Task>> getTasks() async {
    return List<Task>.unmodifiable(_tasks);
  }

  @override
  Future<Task> addTask(String title) async {
    final task = Task(id: 'task-${_nextId++}', title: title);
    _tasks.add(task);
    return task;
  }

  @override
  Future<Task> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw StateError('Tugas dengan id $id tidak ditemukan.');
    }
    final updated = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );
    _tasks[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw StateError('Tugas dengan id $id tidak ditemukan.');
    }
    _tasks.removeAt(index);
  }
}
