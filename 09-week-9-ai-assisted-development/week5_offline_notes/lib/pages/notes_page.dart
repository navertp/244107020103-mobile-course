import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/local/note.dart';
import '../data/note_providers.dart';
import '../data/post_providers.dart';
import '../data/sync.dart';
import '../features/notes/presentation/providers/search_providers.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_empty_state.dart';
import '../widgets/notes_search_bar.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _AddNoteDialog(),
    );
    if (title != null && title.isNotEmpty) {
      await ref.read(notesProvider.notifier).add(title);
    }
  }

  Widget _buildNotesList(
    BuildContext context,
    WidgetRef ref,
    List<Note> notes,
    String query,
  ) {
    if (notes.isEmpty) {
      return NotesEmptyState(
        query: query,
        onResetSearch: () => ref.read(searchQueryProvider.notifier).clear(),
      );
    }
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, i) {
        final note = notes[i];
        return NoteTile(
          note: note,
          onTap: () => context.push('/note/${note.id}'),
          onDelete: () => ref.read(notesProvider.notifier).remove(note.id!),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(filteredNotesProvider);
    final query = ref.watch(searchQueryProvider);
    final dirtyCount = ref.watch(dirtyCountProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Offline'),
        actions: [
          Switch(
            value: ref.watch(forceOfflineProvider),
            onChanged: (v) => ref.read(forceOfflineProvider.notifier).set(v),
          ),
          IconButton(
            tooltip: 'Sinkronkan',
            icon: Badge(
              label: Text('$dirtyCount'),
              isLabelVisible: dirtyCount > 0,
              child: const Icon(Icons.sync),
            ),
            onPressed: () async {
              if (ref.read(forceOfflineProvider)) return;
              await syncNotes(ref.read(noteRepositoryProvider));
              ref.invalidate(notesProvider);
            },
          ),
          IconButton(
            tooltip: 'Posts',
            icon: const Icon(Icons.cloud_outlined),
            onPressed: () => context.push('/posts'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNote(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const NotesSearchBar(),
          Expanded(
            child: notesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('$err')),
              data: (notes) => _buildNotesList(context, ref, notes, query),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddNoteDialog extends StatefulWidget {
  const _AddNoteDialog();

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan baru'),
      content: TextField(controller: _controller, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
