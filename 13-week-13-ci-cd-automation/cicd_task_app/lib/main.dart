import 'package:flutter/material.dart';

import 'presentation/ci_task_page.dart';

void main() {
  runApp(const CicdTaskApp());
}

class CicdTaskApp extends StatelessWidget {
  const CicdTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CI/CD Task Board',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CiTaskPage(),
    );
  }
}
