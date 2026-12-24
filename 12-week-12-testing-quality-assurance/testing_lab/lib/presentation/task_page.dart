import 'package:flutter/material.dart';

import '../domain/task.dart';
import '../domain/task_service.dart';
import '../is_valid_task_title.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key, required this.service});

  final TaskService service;

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TextEditingController _titleController = TextEditingController();

  List<Task> _tasks = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;
  String? _validationError;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _actionError = null;
    });

    try {
      final loaded = await widget.service.loadTasks();
      if (!mounted) {
        return;
      }
      setState(() {
        _tasks = loaded;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = 'Gagal memuat tugas: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTask() async {
    final rawTitle = _titleController.text;
    final validationError = validateTaskTitle(rawTitle);
    if (validationError != null) {
      setState(() {
        _validationError = validationError;
        _actionError = null;
      });
      return;
    }

    setState(() {
      _validationError = null;
      _actionError = null;
      _isSaving = true;
    });

    try {
      final created = await widget.service.createTask(rawTitle);
      if (!mounted) {
        return;
      }
      _titleController.clear();
      setState(() {
        _tasks = [..._tasks, created];
        _isSaving = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _actionError = 'Gagal menyimpan tugas: $error';
        _isSaving = false;
      });
    }
  }

  Future<void> _toggleTask(Task task) async {
    setState(() {
      _actionError = null;
    });
    try {
      final updated = await widget.service.toggleTask(task.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _tasks = _tasks
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _actionError = 'Gagal memperbarui status tugas: $error';
      });
    }
  }

  Future<void> _deleteTask(Task task) async {
    setState(() {
      _actionError = null;
    });
    try {
      await widget.service.deleteTask(task.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _tasks = _tasks.where((item) => item.id != task.id).toList();
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _actionError = 'Gagal menghapus tugas: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.service.countCompleted(_tasks);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                key: const Key('task-summary-chip'),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('task-title-field'),
                      controller: _titleController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _saveTask(),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() {
                            _validationError = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Judul tugas',
                        hintText: 'Contoh: Baca materi pengujian',
                        border: const OutlineInputBorder(),
                        errorText: _validationError,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      key: const Key('save-task-button'),
                      onPressed: _isSaving ? null : _saveTask,
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
              if (_actionError != null) ...[
                const SizedBox(height: 12),
                MaterialBanner(
                  key: const Key('action-error-banner'),
                  content: Text(_actionError!),
                  actions: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _actionError = null;
                        });
                      },
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(key: Key('loading-indicator')),
            SizedBox(height: 12),
            Text('Memuat daftar tugas...'),
          ],
        ),
      );
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              _loadError!,
              key: const Key('error-message'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('retry-button'),
              onPressed: _loadTasks,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (_tasks.isEmpty) {
      return const Center(
        child: Column(
          key: Key('empty-state'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_outlined, size: 48),
            SizedBox(height: 12),
            Text('Belum ada tugas.'),
            SizedBox(height: 4),
            Text(
              'Tambahkan tugas baru menggunakan formulir di atas.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Card(
          key: Key('task-card-${task.id}'),
          child: ListTile(
            leading: Checkbox(
              key: Key('task-checkbox-${task.id}'),
              value: task.isCompleted,
              onChanged: (_) => _toggleTask(task),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            trailing: IconButton(
              key: Key('delete-task-${task.id}'),
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus tugas',
              onPressed: () => _deleteTask(task),
            ),
          ),
        );
      },
    );
  }
}
