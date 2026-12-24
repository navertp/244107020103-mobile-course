TUJUAN

Menerapkan workflow AI-assisted development yang bertanggung jawab (prompt, generate, verify, test, refactor, explain) untuk menambahkan satu fitur kecil pencarian judul catatan dan empty state pada aplikasi week5_offline_notes tanpa merusak pemisahan layer Clean Architecture. Fokus utama bukan seberapa banyak kode yang dihasilkan AI, melainkan kemampuan memverifikasi API, menangkap halusinasi atau bug dengan test merah, memindahkan logika filter ke use case domain murni, serta mendokumentasikan keputusan terima dan tolak secara terukur.

FITUR UTAMA

- Pencarian judul catatan secara real-time dan case-insensitive (mengabaikan huruf besar atau kecil serta spasi di tepi query)
- Empty state khusus saat hasil pencarian kosong lengkap dengan tombol Reset pencarian
- Empty state bawaan saat belum ada catatan sama sekali di SQLite
- Logika filter dipisahkan ke fungsi murni filterNotes dan use case SearchNotes di layer domain tanpa import Flutter, Dio, atau SQLite
- Pengelolaan state pencarian memakai NotifierProvider Riverpod 3 (SearchQueryNotifier dan filteredNotesProvider)
- Pemecahan widget pencarian (NotesSearchBar) dan tampilan kosong (NotesEmptyState) agar NotesPage tetap pendek dan mudah diuji
- Pengujian unit domain dan provider (search_filter_test.dart) serta widget test empty state (notes_search_widget_test.dart)

STACK TEKNOLOGI

- Flutter
- Dart
- flutter_riverpod
- sqflite
- shared_preferences
- go_router
- dio
- flutter_test dan flutter_lints

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 09-week-9-ai-assisted-development/week5_offline_notes)
2. Unduh dependensi package (flutter pub get)
3. Jalankan aplikasi di emulator atau perangkat fisik (flutter run)
4. Periksa kualitas kode (flutter analyze)
5. Periksa format kode (dart format --set-exit-if-changed .)
6. Jalankan seluruh pengujian (flutter test)

MINI PROJECT

Tambahkan satu fitur kecil (search judul catatan + empty state) dengan AI pada project Minggu 5 tanpa membuat project baru:

1. Fitur search judul catatan dan empty state berjalan di perangkat dengan tiga skenario uji manual (query kosong, query cocok, dan query tidak cocok).

Daftar catatan awal menampilkan seluruh catatan dari SQLite. Saat mengetik query "belanja" (huruf kecil), filter mencocokkan "Belanja bulanan" dan "BELANJA alat tulis" secara case-insensitive. Saat mengetik query "zzz-tak-ada", muncul empty state dengan pesan dan tombol Reset pencarian untuk mengembalikan seluruh daftar.

![Daftar catatan awal saat query kosong](screenshots/w9-app-list.png)

![Hasil pencarian cocok secara case-insensitive](screenshots/w9-app-search-match.png)

![Empty state pencarian saat query tidak cocok](screenshots/w9-app-search-empty.png)

2. Sertakan prompt 5 slot, konteks yang ditempel, output awal AI, dan bukti temuan bug atau halusinasi di docs/ai-log.md.

Prompt 5 slot (Peran, Konteks, Tugas, Batas, Output) dan konteks relevan dari pubspec.yaml serta model Note didokumentasikan tanpa menempel secret di docs/ai-log.md. Pada output awal AI ditemukan tiga masalah: pemakaian StateProvider gaya Riverpod v2, logika filter case-sensitive di dalam NotesPage.build(), dan pembuatan TextEditingController di dalam build().

![Prompt 5 slot dan temuan verifikasi awal AI](screenshots/w9-prompt-5slot.png)

Bug filter case-sensitive dibuktikan lebih dulu lewat siklus debug test merah sebelum dipindahkan ke use case murni SearchNotes di lib/features/notes/domain/usecases/search_notes.dart hingga seluruh test hijau.

![Bukti siklus debug test merah menjadi hijau](screenshots/w9-debug-red-green.png)

3. Bukti mesin hijau: flutter analyze, dart format, dan flutter test lulus tanpa error.

![Hasil analyze, format, dan seluruh test lulus](screenshots/w9-mesin-hijau.png)

Pemeriksaan grep sterilitas membuktikan domain bebas dari import Flutter, Dio, SQLite, maupun Firebase, serta pages dan widgets bebas dari akses SQLite, Dio, maupun StateProvider lama.

![Verifikasi grep sterilitas layer domain dan presentation](screenshots/w9-grep-verifikasi.png)

4. Tabel terima dan tolak saran AI beserta alasan teknis dan bukti grep atau test di docs/ai-log.md.

Seluruh keputusan review AI (2 temuan diterima dengan bukti test, 1 temuan ditolak dengan alasan teknis) serta keputusan per file (terima, terima + refactor, tolak + tulis manual) tersimpan di docs/ai-log.md.

5. Struktur folder portfolio 09-week-9-ai-assisted-development/ berisi week5_offline_notes/, docs/ai-log.md, screenshots/, dan README.md.

AI PROMPT CHALLENGE

1. Prompt Review AI

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data),
Riverpod, SQLite + Dio.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

![Prompt AI review challenge dan keputusan final](screenshots/w9-ai-review-keputusan.png)

2. Tabel usulan AI vs keputusan final

| Usulan AI | Level | Keputusan final | Alasan teknis |
| --- | --- | --- | --- |
| Dispose TextEditingController di dialog tambah catatan dan sinkronkan teks NotesSearchBar saat Reset pencarian ditekan | Blocker | Diterima | Mencegah memory leak dan memastikan kolom input ikut kosong saat tombol reset ditekan, terverifikasi pada widget test |
| Kembalikan List.unmodifiable dari filterNotes | Saran | Diterima | Menjaga immutability kontrak domain agar presentation tidak mengubah list sumber, terverifikasi lewat unit test |
| Pindahkan pencarian ke query SQL LIKE setiap ketikan dan tambah package rxdart untuk debounce | Saran | Ditolak | Melanggar batas tanpa package baru dan tidak sepadan untuk data catatan lokal berukuran kecil yang sudah ada di memori, serta mengurangi keterujian domain murni |

3. AI Verification Checklist:
- Minimal 1 temuan AI terbukti benar dengan bukti lalu diperbaiki: ya, 2 temuan (dispose controller + sinkronisasi reset dan immutability List.unmodifiable) dibuktikan dan diuji pada widget test serta unit test
- Minimal 1 temuan AI ditolak dengan alasan tertulis: ya, usulan SQL LIKE per keystroke + package rxdart ditolak dengan alasan tertulis
- Keputusan tiap file (terima, terima + refactor, tolak + tulis manual): terdokumentasi lengkap pada bagian 4 docs/ai-log.md
- Mampu menjelaskan tiap keputusan tanpa membuka AI: ya, seluruh alur dari widget ke provider ke use case domain dan repository dipahami dan diuji langsung

HASIL REFACTORING CHALLENGE

1. Memecah kode UI pencarian menjadi dua widget kecil tersendiri (lib/widgets/notes_search_bar.dart dan lib/widgets/notes_empty_state.dart) sehingga setiap fungsi build berada di bawah 40 baris dan NotesPage tetap ringkas.

2. Memindahkan seluruh aturan filter dan normalisasi query dari widget ke fungsi murni filterNotes serta use case SearchNotes di lib/features/notes/domain/usecases/search_notes.dart agar bisa diuji tanpa Flutter maupun SQLite.

3. Menghapus import mati yang dikomentari di notes_page.dart, mengganti StateProvider gaya lama menjadi NotifierProvider Riverpod 3 di search_providers.dart, serta memastikan grep sterilitas 0 temuan dan flutter analyze bersih.

HASIL TEST

```text
flutter analyze -> No issues found! (ran in 11.7s)
dart format --set-exit-if-changed . -> Formatted 25 files (0 changed) in 0.09 seconds.
flutter test -> 00:02 +16: All tests passed!
```

Rincian 16 test yang lulus:
- test/search_filter_test.dart: 8 test (query kosong, spasi, case-insensitive, trim, tak cocok, immutability use case, provider sukses dan error dengan repository palsu)
- test/notes_search_widget_test.dart: 3 widget test (query cocok, empty state + reset pencarian, dan daftar kosong bawaan)
- test/note_test.dart: 4 test bawaan model Note dan notesProvider
- test/widget_test.dart: 1 smoke test NotesPage

REFLEKSI

Satu halusinasi AI apa yang Anda temukan dan bagaimana membuktikannya?

  AI sempat menyarankan pemakaian StateProvider gaya Riverpod v2 dan menulis filter case-sensitive langsung di dalam NotesPage.build(). Saya membuktikannya dengan memeriksa versi flutter_riverpod 3.4.3 di pubspec.yaml (proyek memakai pola NotifierProvider), menjalankan grep untuk memastikan layer tetap steril, serta membuat test merah dengan query "belanja" terhadap judul "Belanja bulanan" yang gagal karena case-sensitive sebelum dipindahkan ke use case murni SearchNotes.

Prompt mana yang paling membantu dan apa yang Anda ubah?

  Prompt 5 slot yang menyebutkan versi package dari pubspec.yaml, batas arsitektur presentation -> domain <- data, dan larangan memanggil SQLite dari widget paling membantu karena mempersempit ruang tebakan AI. Yang saya ubah dari prompt awal adalah menambahkan batas panjang method UI maksimal 40 baris serta meminta pemisahan empty state daftar kosong vs hasil pencarian kosong lengkap dengan widget test.

Satu refactor apa yang Anda lakukan pada kode AI?

  Saya memindahkan logika penyaringan judul dari widget ke fungsi murni filterNotes dan use case SearchNotes di lib/features/notes/domain/usecases/search_notes.dart, sekaligus memecah kolom pencarian ke NotesSearchBar (ConsumerStatefulWidget) agar TextEditingController tidak dibuat ulang di setiap build dan tetap sinkron saat tombol Reset pencarian ditekan.

Keputusan terima/tolak mana yang paling sulit?

  Keputusan menolak saran AI untuk mengganti pencarian in-memory dengan query SQL LIKE per ketikan ditambah package rxdart adalah yang paling perlu dipertimbangkan. Secara teori query SQL terasa lebih rapi untuk data puluhan ribu baris, tetapi untuk aplikasi catatan offline skala kecil di proyek ini penambahan dependensi baru dan I/O disk berulang justru menambah kompleksitas serta menyulitkan pengujian domain murni tanpa manfaat nyata.
