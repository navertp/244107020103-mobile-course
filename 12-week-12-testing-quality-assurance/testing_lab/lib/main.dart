import 'package:flutter/material.dart';

import 'data/in_memory_task_repository.dart';
import 'domain/task_service.dart';
import 'presentation/task_page.dart';

void main() {
  runApp(const TestingLabApp());
}

class TestingLabApp extends StatelessWidget {
  const TestingLabApp({super.key, this.service});

  final TaskService? service;

  @override
  Widget build(BuildContext context) {
    final taskService = service ?? TaskService(InMemoryTaskRepository());
    return MaterialApp(
      title: 'Testing Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: TaskPage(service: taskService),
    );
  }
}
