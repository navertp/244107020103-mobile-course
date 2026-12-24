class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.completed = false,
  });

  final String id;
  final String title;
  final bool completed;

  TaskItem copyWith({String? id, String? title, bool? completed}) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }
}
