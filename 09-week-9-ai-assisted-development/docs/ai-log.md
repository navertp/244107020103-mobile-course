AI LOG MINGGU 9 - AI-ASSISTED DEVELOPMENT (SEARCH CATATAN OFFLINE)

Dokumen ini mencatat seluruh alur AI-assisted development (prompt, generate,
verify, test, refactor, explain) untuk penambahan fitur pencarian judul catatan
dan empty state pada proyek week5_offline_notes.

1. PROMPT 5 SLOT DAN KONTEKS (PRAKTIKUM 1)

1.1 Prompt inti (5 slot)

```text
Peran: senior Flutter dev
Konteks: week5_offline_notes (Riverpod 3.4.3, sqflite 2.4.4+1, dio 5.11.1,
go_router 18.0.2), arsitektur presentation -> domain <- data, daftar catatan
di NotesPage memakai notesProvider (AsyncNotifier<List<Note>>).
Tugas: tambah fitur search judul notes + empty state pencarian dengan tombol
reset pencarian.
Batas: jangan panggil SQLite atau Dio dari widget, jangan tambah package baru,
letakkan aturan filter pada use case domain murni Dart, setiap method UI
maksimal 40 baris, maksimal 80 baris per file baru.
Output: kode fitur search, 3+ test case unit (sukses, case-insensitive, query
tak cocok), 1 widget test empty state, dan langkah uji manual.
```

1.2 Konteks yang ditempel ke AI (tanpa secret)

- Struktur folder: lib/data/{local,models,repositories}, lib/pages, lib/widgets.
- Kontrak model Note (lib/data/local/note.dart): id, title, body, updatedAt, dirty.
- Kontrak provider notesProvider (AsyncNotifierProvider<NotesNotifier, List<Note>>).
- Versi package dari pubspec.yaml (flutter_riverpod ^3.4.3, sqflite ^2.4.4+1).
- Tidak ada token, password, atau API key yang ditempel (bila ada kredensial
  diganti TOKEN_PLACEHOLDER).

2. OUTPUT AWAL AI DAN HALUSINASI / BUG YANG DITEMUKAN (PRAKTIKUM 2)

2.1 Ringkasan output awal AI (sebelum verifikasi)

AI awalnya mengusulkan tiga hal yang bermasalah bila langsung diterima mentah:
1. Menggunakan `StateProvider<String>((ref) => '')` (API gaya Riverpod v2 lama)
   dan sempat menyarankan `ref.watch(searchProvider.notifier).state = v`.
2. Menulis logika filter langsung di dalam `NotesPage.build()` dengan kode:
   `notes.where((n) => n.title.contains(query)).toList()` (case-sensitive dan
   tidak melakukan trim spasi, sehingga query "belanja" gagal menemukan
   "Belanja bulanan" dan melanggar pemisahan layer).
3. Membuat `TextEditingController` baru di dalam `build()` `ConsumerWidget`,
   yang menyebabkan kursor meloncat ke awal setiap rebuild dan memory leak.

2.2 Bukti verifikasi 6 langkah

1. Baca tiap baris: ditemukan 3 masalah di atas (API lama, bug case-sensitive
   di widget, dan controller di dalam build).
2. Cek import (grep sterilitas):
   - Domain (`lib/features/notes/domain`): 0 import `flutter`, `dio`, `sqflite`, `firebase`.
   - Presentation (`lib/pages`, `lib/widgets`): 0 panggilan `openDatabase`, `sqflite`, `Dio(`, `StateProvider`.
3. Cek API terhadap `pubspec.yaml` (`flutter_riverpod: ^3.4.3`):
   `NotifierProvider<SearchQueryNotifier, String>` adalah pola baku Riverpod 3
   yang konsisten dengan `NotesNotifier` pada proyek ini.
4. Debug siklus test merah -> hijau (Praktikum 3):
   - Reproduksi bug awal: input `'belanja'` pada daftar berisi `'Belanja bulanan'`
     dan `'BELANJA alat tulis'`.
   - Test merah (pada filter case-sensitive awal):
     `Expected: has length <2>, Actual: []: has length <0>`.
   - Isolasi & perbaikan: memindahkan filter ke fungsi murni `filterNotes` dan
     use case `SearchNotes` di `lib/features/notes/domain/usecases/search_notes.dart`
     dengan `query.trim().toLowerCase()` dan `note.title.toLowerCase().contains(normalized)`.
   - Test hijau: `flutter test test/search_filter_test.dart` lulus 8/8 test,
     `test/notes_search_widget_test.dart` lulus 3/3 widget test, total seluruh
     suite 16/16 test lulus.
5. Static analysis & format:
   - `flutter analyze`: No issues found!
   - `dart format --set-exit-if-changed .`: 0 files changed (exit code 0).
6. Uji manual 3 query di perangkat Android fisik (`OBINPVAUP7E6TCVW`):
   - Query kosong: tampil seluruh 3 catatan (`Belanja bulanan`, `BELANJA alat tulis`, `Jadwal kuliah Mobile`).
   - Query cocok (`belanja`): tampil 2 catatan secara case-insensitive.
   - Query tak cocok (`zzz-tak-ada`): tampil empty state `Tidak ada catatan untuk "zzz-tak-ada".` + tombol `Reset pencarian`.

3. AI CHALLENGE: PROMPT REVIEW DAN KEPUTUSAN FINAL

3.1 Prompt Review AI (disalin persis dari jobsheet)

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data),
Riverpod, SQLite + Dio.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

3.2 Output 3 temuan AI

1. [Blocker] `TextEditingController` pada `NotesPage` (dialog `_addNote`) tidak
   di-`dispose()` setelah `showDialog` selesai, dan `NotesSearchBar` harus
   menyinkronkan teks controller saat tombol `Reset pencarian` memanggil
   `searchQueryProvider.notifier.clear()`.
2. [Saran] Hasil `filterNotes` sebaiknya dikembalikan sebagai list tidak dapat
   diubah (`List.unmodifiable`) agar presentation tidak memutasi koleksi dari
   domain secara tidak sengaja.
3. [Saran] Ganti filter in-memory di domain dengan query SQL `LIKE` langsung di
   SQLite (`SELECT * FROM notes WHERE title LIKE ?`) pada setiap `onChanged`,
   serta tambahkan package `rxdart` untuk debounce 300ms.

3.3 Tabel usulan AI vs keputusan final

| No | Temuan / Usulan AI | Level | Bukti Verifikasi | Keputusan Final | Alasan Teknis |
| --- | --- | --- | --- | --- | --- |
| 1 | Dispose `TextEditingController` dan sinkronisasi teks `NotesSearchBar` saat reset | Blocker | Pembacaan `notes_page.dart` dan widget test `notes_search_widget_test.dart` (tombol `Reset pencarian` mengosongkan input dan mengembalikan daftar) | Diterima | Mencegah memory leak dan memastikan kolom input ikut kosong saat tombol reset ditekan |
| 2 | Kembalikan `List<Note>.unmodifiable` dari `filterNotes` | Saran | Diuji di `search_filter_test.dart` (`throwsUnsupportedError` saat mencoba mutasi hasil) | Diterima | Perubahan 2 baris yang menjaga immutability kontrak domain tanpa overhead |
| 3 | Pindahkan search ke query SQL `LIKE` per keystroke + tambah package `rxdart` | Saran | Proyek offline notes berskala kecil (puluhan catatan sudah di memori `notesProvider`), melanggar batas tanpa package baru | Ditolak | Menambah dependensi eksternal (`rxdart`) dan I/O disk berulang per ketikan tidak sepadan; filter domain murni jauh lebih cepat dan mudah diunit-test tanpa SQLite |

4. KEPUTUSAN PER FILE

| File | Keputusan | Ringkasan Alasan |
| --- | --- | --- |
| `lib/features/notes/domain/usecases/search_notes.dart` | Tolak draft AI + tulis manual / refactor | Draft AI meletakkan filter case-sensitive di widget; dipindah ke domain murni tanpa import Flutter/SQLite |
| `lib/features/notes/presentation/providers/search_providers.dart` | Terima + refactor | Mengganti `StateProvider` (gaya lama) menjadi `NotifierProvider` Riverpod 3 + `filteredNotesProvider` |
| `lib/widgets/notes_search_bar.dart` | Terima + refactor | Dipecah menjadi `ConsumerStatefulWidget` tersendiri agar controller terkelola dan sinkron saat reset |
| `lib/widgets/notes_empty_state.dart` | Terima + refactor | Memisahkan empty state daftar kosong vs hasil pencarian kosong agar `NotesPage` tetap ringkas (< 40 baris per method) |
| `lib/pages/notes_page.dart` | Terima + refactor | Menghapus dead import komentar, menambahkan `controller.dispose()`, dan menghubungkan `filteredNotesProvider` |
| `test/search_filter_test.dart` | Terima + perluas | Menambahkan 8 unit test domain + provider dengan repository palsu termasuk error path dan immutability |
| `test/notes_search_widget_test.dart` | Terima + perluas | Menambahkan 3 widget test: query cocok, empty state + reset pencarian, dan daftar kosong bawaan |
