import '../../../../data/local/note.dart';

/// Menyaring daftar catatan berdasarkan judul tanpa membedakan huruf besar/kecil.
List<Note> filterNotes(List<Note> notes, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return List<Note>.unmodifiable(notes);
  return List<Note>.unmodifiable(
    notes.where((note) => note.title.toLowerCase().contains(normalized)),
  );
}

class SearchNotes {
  const SearchNotes();

  List<Note> call(List<Note> notes, String query) => filterNotes(notes, query);
}
