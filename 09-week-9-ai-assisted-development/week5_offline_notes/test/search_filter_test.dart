import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/note_providers.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/search_notes.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/search_providers.dart';

class _FakeNoteRepository extends NoteRepository {
  _FakeNoteRepository({this.items = const [], this.throwError = false})
    : super(openDb: () => throw UnimplementedError());

  final List<Note> items;
  final bool throwError;

  @override
  Future<List<Note>> fetchNotes() async {
    if (throwError) throw Exception('db error (simulasi)');
    return items;
  }

  @override
  Future<int> countDirty() async => items.where((n) => n.dirty).length;
}

void main() {
  final sampleNotes = [
    Note(id: 1, title: 'Belanja bulanan', updatedAt: DateTime(2026, 10, 18)),
    Note(id: 2, title: 'BELANJA alat tulis', updatedAt: DateTime(2026, 10, 18)),
    Note(
      id: 3,
      title: 'Jadwal kuliah Mobile',
      updatedAt: DateTime(2026, 10, 18),
    ),
  ];

  group('filterNotes & SearchNotes (domain murni)', () {
    test('query kosong mengembalikan seluruh daftar catatan', () {
      expect(filterNotes(sampleNotes, ''), hasLength(3));
    });

    test('query hanya spasi mengembalikan seluruh daftar catatan', () {
      expect(filterNotes(sampleNotes, '   '), hasLength(3));
    });

    test('filter abaikan huruf besar/kecil', () {
      final result = filterNotes(sampleNotes, 'belanja');
      expect(result, hasLength(2));
      expect(result.map((n) => n.id), [1, 2]);
    });

    test('spasi di awal dan akhir query di-trim sebelum mencocokkan', () {
      final result = filterNotes(sampleNotes, '  mobile  ');
      expect(result, hasLength(1));
      expect(result.first.title, 'Jadwal kuliah Mobile');
    });

    test('query tak cocok kembalikan kosong', () {
      expect(filterNotes(sampleNotes, 'zzz-tak-ada'), isEmpty);
    });

    test('use case SearchNotes tidak memodifikasi daftar sumber', () {
      const useCase = SearchNotes();
      final result = useCase(sampleNotes, 'belanja');
      expect(result, hasLength(2));
      expect(sampleNotes, hasLength(3));
      expect(() => result.add(sampleNotes.first), throwsUnsupportedError);
    });
  });

  group('filteredNotesProvider dengan repository palsu', () {
    test('menyaring daftar sesuai perubahan searchQueryProvider', () async {
      final container = ProviderContainer(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            _FakeNoteRepository(items: sampleNotes),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notesProvider.future);
      expect(container.read(filteredNotesProvider).value, hasLength(3));

      container.read(searchQueryProvider.notifier).setQuery('BELANJA');
      expect(container.read(filteredNotesProvider).value, hasLength(2));

      container.read(searchQueryProvider.notifier).setQuery('zzz-tak-ada');
      expect(container.read(filteredNotesProvider).value, isEmpty);

      container.read(searchQueryProvider.notifier).clear();
      expect(container.read(filteredNotesProvider).value, hasLength(3));
    });

    test('meneruskan error repository tanpa menelan exception', () async {
      final container = ProviderContainer(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            _FakeNoteRepository(throwError: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(notesProvider.future),
        throwsA(isA<Exception>()),
      );
      expect(container.read(filteredNotesProvider).hasError, isTrue);
    });
  });
}
