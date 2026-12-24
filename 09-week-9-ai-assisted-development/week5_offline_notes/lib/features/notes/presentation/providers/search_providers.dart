import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/local/note.dart';
import '../../../../data/note_providers.dart';
import '../../domain/usecases/search_notes.dart';

final searchNotesUseCaseProvider = Provider<SearchNotes>(
  (ref) => const SearchNotes(),
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final filteredNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final notesAsync = ref.watch(notesProvider);
  final query = ref.watch(searchQueryProvider);
  final searchNotes = ref.watch(searchNotesUseCaseProvider);
  return notesAsync.whenData((notes) => searchNotes(notes, query));
});
