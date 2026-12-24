import '../is_valid_task_title.dart';
import 'task.dart';
import 'task_repository.dart';

class TaskValidationException implements Exception {
  const TaskValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TaskService {
  TaskService(this._repository);

  final TaskRepository _repository;

  Future<List<Task>> loadTasks() {
    return _repository.getTasks();
  }

  Future<Task> createTask(String rawTitle) async {
    final validationError = validateTaskTitle(rawTitle);
    if (validationError != null) {
      throw TaskValidationException(validationError);
    }
    return _repository.addTask(rawTitle.trim());
  }

  Future<Task> toggleTask(String id) {
    return _repository.toggleTask(id);
  }

  Future<void> deleteTask(String id) {
    return _repository.deleteTask(id);
  }

  int countCompleted(List<Task> tasks) {
    return tasks.where((task) => task.isCompleted).length;
  }
}
