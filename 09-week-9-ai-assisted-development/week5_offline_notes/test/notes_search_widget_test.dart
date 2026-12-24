import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/note_providers.dart';
import 'package:week5_offline_notes/pages/notes_page.dart';

class _SeededNotesNotifier extends NotesNotifier {
  _SeededNotesNotifier(this._items);

  final List<Note> _items;

  @override
  Future<List<Note>> build() async => _items;
}

Widget _wrapWithNotes(List<Note> items) {
  return ProviderScope(
    overrides: [
      notesProvider.overrideWith(() => _SeededNotesNotifier(items)),
      dirtyCountProvider.overrideWith((ref) => 0),
    ],
    child: const MaterialApp(home: NotesPage()),
  );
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

  testWidgets('query cocok menyaring daftar catatan tanpa beda kapital', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithNotes(sampleNotes));
    await tester.pumpAndSettle();

    expect(find.text('Belanja bulanan'), findsOneWidget);
    expect(find.text('Jadwal kuliah Mobile'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('notes_search_field')),
      'belanja',
    );
    await tester.pumpAndSettle();

    expect(find.text('Belanja bulanan'), findsOneWidget);
    expect(find.text('BELANJA alat tulis'), findsOneWidget);
    expect(find.text('Jadwal kuliah Mobile'), findsNothing);
  });

  testWidgets(
    'query tidak cocok menampilkan empty state dan tombol reset mengembalikan daftar',
    (tester) async {
      await tester.pumpWidget(_wrapWithNotes(sampleNotes));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('notes_search_field')),
        'zzz-tak-ada',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Tidak ada catatan untuk "zzz-tak-ada".'),
        findsOneWidget,
      );
      expect(find.text('Reset pencarian'), findsOneWidget);

      await tester.tap(find.text('Reset pencarian'));
      await tester.pumpAndSettle();

      expect(find.text('Belanja bulanan'), findsOneWidget);
      expect(find.text('Jadwal kuliah Mobile'), findsOneWidget);
    },
  );

  testWidgets('daftar kosong menampilkan empty state bawaan', (tester) async {
    await tester.pumpWidget(_wrapWithNotes(const []));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada catatan.'), findsOneWidget);
    expect(find.text('Reset pencarian'), findsNothing);
  });
}
