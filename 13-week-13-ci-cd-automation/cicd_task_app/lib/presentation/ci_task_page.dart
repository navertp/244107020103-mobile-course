import 'package:flutter/material.dart';

import '../domain/task_item.dart';
import '../domain/task_validator.dart';

const String appBuildVersion = '1.0.0+1';
const String appEnvironment = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'staging',
);

class CiTaskPage extends StatefulWidget {
  const CiTaskPage({super.key});

  @override
  State<CiTaskPage> createState() => _CiTaskPageState();
}

class _CiTaskPageState extends State<CiTaskPage> {
  final TextEditingController _controller = TextEditingController();
  final List<TaskItem> _tasks = <TaskItem>[
    const TaskItem(id: '1', title: 'Jalankan dart format dan flutter analyze'),
    const TaskItem(id: '2', title: 'Verifikasi unit dan widget test'),
  ];

  int _nextId = 3;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTask() {
    final validationError = validateTaskTitle(_controller.text);
    if (validationError != null) {
      setState(() {
        _errorText = validationError;
      });
      return;
    }

    setState(() {
      _tasks.add(
        TaskItem(id: '${_nextId++}', title: _controller.text.trim()),
      );
      _controller.clear();
      _errorText = null;
    });
  }

  void _toggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(
          completed: !_tasks[index].completed,
        );
      }
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _tasks.where((task) => task.completed).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CI/CD Task Board'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                key: const Key('progress-chip'),
                label: Text('$completedCount/${_tasks.length} selesai'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Versi: v$appBuildVersion',
                        key: Key('version-label'),
                      ),
                      Text(
                        'Env: $appEnvironment',
                        key: const Key('env-label'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('task-title-field'),
                      controller: _controller,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addTask(),
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() {
                            _errorText = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Checklist rilis',
                        hintText: 'Contoh: Bangun APK dan AAB',
                        border: const OutlineInputBorder(),
                        errorText: _errorText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      key: const Key('add-task-button'),
                      onPressed: _addTask,
                      child: const Text('Tambah'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _tasks.isEmpty
                    ? const Center(
                        key: Key('empty-state'),
                        child: Text('Belum ada checklist rilis.'),
                      )
                    : ListView.separated(
                        itemCount: _tasks.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Card(
                            child: ListTile(
                              leading: Checkbox(
                                key: Key('task-checkbox-${task.id}'),
                                value: task.completed,
                                onChanged: (_) => _toggleTask(task.id),
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.completed
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              trailing: IconButton(
                                key: Key('delete-task-${task.id}'),
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Hapus item',
                                onPressed: () => _deleteTask(task.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
