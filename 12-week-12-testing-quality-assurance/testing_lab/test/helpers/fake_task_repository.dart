import 'dart:async';

import 'package:testing_lab/domain/task.dart';
import 'package:testing_lab/domain/task_repository.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    List<Task> initialTasks = const [],
    this.loadError,
    this.addError,
    this.toggleError,
    this.deleteError,
    this.loadCompleter,
  }) : _tasks = List<Task>.from(initialTasks),
       _nextId = initialTasks.length + 1;

  final List<Task> _tasks;
  int _nextId;

  Exception? loadError;
  Exception? addError;
  Exception? toggleError;
  Exception? deleteError;
  Completer<List<Task>>? loadCompleter;

  int getTasksCallCount = 0;
  int addCallCount = 0;

  @override
  Future<List<Task>> getTasks() async {
    getTasksCallCount++;
    if (loadCompleter != null) {
      return loadCompleter!.future;
    }
    if (loadError != null) {
      throw loadError!;
    }
    return List<Task>.unmodifiable(_tasks);
  }

  @override
  Future<Task> addTask(String title) async {
    addCallCount++;
    if (addError != null) {
      throw addError!;
    }
    final task = Task(id: 'fake-${_nextId++}', title: title);
    _tasks.add(task);
    return task;
  }

  @override
  Future<Task> toggleTask(String id) async {
    if (toggleError != null) {
      throw toggleError!;
    }
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw StateError('Tugas $id tidak ditemukan');
    }
    final updated = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );
    _tasks[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    if (deleteError != null) {
      throw deleteError!;
    }
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw StateError('Tugas $id tidak ditemukan');
    }
    _tasks.removeAt(index);
  }
}
