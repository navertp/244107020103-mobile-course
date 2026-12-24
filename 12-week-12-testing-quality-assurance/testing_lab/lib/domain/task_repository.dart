import 'task.dart';

abstract interface class TaskRepository {
  Future<List<Task>> getTasks();

  Future<Task> addTask(String title);

  Future<Task> toggleTask(String id);

  Future<void> deleteTask(String id);
}
