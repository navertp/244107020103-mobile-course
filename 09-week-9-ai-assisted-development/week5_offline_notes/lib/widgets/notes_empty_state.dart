import 'package:flutter/material.dart';

class NotesEmptyState extends StatelessWidget {
  const NotesEmptyState({
    required this.query,
    required this.onResetSearch,
    super.key,
  });

  final String query;
  final VoidCallback onResetSearch;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.note_outlined, size: 48),
            SizedBox(height: 8),
            Text('Belum ada catatan.'),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 8),
            Text(
              'Tidak ada catatan untuk "$trimmed".',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onResetSearch,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}
