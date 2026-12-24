TUJUAN

Menerapkan strategi pengujian dan jaminan kualitas pada aplikasi Flutter Daftar Tugas (testing_lab) dengan memisahkan lapisan domain, abstraksi repository, service, dan presentasi agar setiap bagian mudah diuji secara deterministik melalui unit test, async fake repository test, widget test, integration test pada perangkat fisik Android, analisis statis, dan evaluasi cakupan kode (code coverage).

FITUR UTAMA

- Validasi judul tugas (isValidTaskTitle dan validateTaskTitle) yang menolak input kosong, hanya spasi, maupun teks yang melebihi 100 karakter
- Kontrak sumber data melalui abstract interface class TaskRepository agar logika bisnis tidak bergantung langsung pada implementasi penyimpanan atau jaringan
- Lapisan TaskService yang menyuntikkan TaskRepository lewat konstruktor, melakukan validasi sebelum menyimpan, dan meneruskan error repository tanpa mengubahnya secara diam-diam menjadi daftar kosong
- Implementasi InMemoryTaskRepository sebagai sumber data lokal yang mengembalikan daftar tidak dapat dimodifikasi langsung (unmodifiable)
- Halaman TaskPage dengan state loading, error beserta tombol Coba lagi, empty state, daftar tugas, penghitung progres selesai, dan banner error untuk kegagalan operasi simpan, ubah status, maupun hapus
- Rangkaian pengujian lengkap meliputi 21 unit test, 9 widget test, 1 integration test end-to-end pada perangkat fisik, serta laporan cakupan baris (coverage/lcov.info)

STACK TEKNOLOGI

- Flutter
- Dart
- flutter_test
- integration_test
- flutter_lints

STRUKTUR PROYEK

```text
testing_lab/
  lib/
    data/
      in_memory_task_repository.dart
    domain/
      task.dart
      task_repository.dart
      task_service.dart
    presentation/
      task_page.dart
    is_valid_task_title.dart
    main.dart
  test/
    helpers/
      fake_task_repository.dart
    in_memory_task_repository_test.dart
    is_valid_task_title_test.dart
    task_page_widget_test.dart
    task_service_test.dart
    widget_test.dart
  integration_test/
    app_test.dart
```

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 12-week-12-testing-quality-assurance/testing_lab)
2. Unduh dependensi package (flutter pub get)
3. Verifikasi analisis statis dan format kode (flutter analyze dan dart format --set-exit-if-changed lib test integration_test)
4. Jalankan seluruh unit test dan widget test beserta cakupan kode (flutter test --coverage)
5. Jalankan integration test pada perangkat Android fisik (flutter test integration_test/app_test.dart -d OBINPVAUP7E6TCVW)
6. Jalankan aplikasi secara interaktif di perangkat atau emulator (flutter run -d OBINPVAUP7E6TCVW)

SKENARIO PENGUJIAN

Daftar skenario perilaku utama, kasus tepi, dan kegagalan yang disusun sebelum implementasi test suite:

| No | Lapisan | Skenario | Hasil yang Diharapkan |
| --- | --- | --- | --- |
| 1 | Unit (Validasi) | Input teks normal dan teks dengan spasi tepi | Diterima (true) dan validateTaskTitle mengembalikan null |
| 2 | Unit (Kasus Tepi) | Input kosong, spasi saja, tab/newline, batas 100 karakter, dan 101 karakter | Kosong/spasi dan 101 karakter ditolak dengan pesan error spesifik, tepat 100 karakter diterima |
| 3 | Unit (Async dan Fake) | TaskService.loadTasks saat repository sukses dan saat melempar Exception | Saat sukses meneruskan daftar tugas, saat gagal melempar Exception tanpa berubah menjadi daftar kosong |
| 4 | Unit (Regresi dan Isolasi) | TaskService.createTask dengan input spasi saja atau lebih dari 100 karakter | Melempar TaskValidationException dan jumlah pemanggilan addTask di FakeTaskRepository tetap 0 |
| 5 | Unit (Repository) | Operasi tambah, toggle, hapus, serta akses id tidak ditemukan pada InMemoryTaskRepository | State diperbarui benar, daftar bersifat unmodifiable, id tidak ditemukan melempar StateError |
| 6 | Widget (State UI) | Kondisi awal kosong, state loading dengan Completer, dan state error dengan tombol Coba lagi | Indikator loading muncul hingga data selesai, error dapat dipulihkan lewat tombol Coba lagi |
| 7 | Widget (Interaksi) | Input tidak valid, tambah tugas valid, tandai selesai, hapus tugas, dan kegagalan simpan/toggle/hapus | Validasi muncul di kolom input, tugas bertambah dan input dibersihkan, progres selesai terbarui, error aksi muncul di banner |
| 8 | Integrasi (Perangkat) | Alur penuh dari tampilan kosong, validasi error, tambah 2 tugas, tandai selesai 1 tugas, lalu hapus 1 tugas | Seluruh alur berjalan mulus pada perangkat Android OBINPVAUP7E6TCVW dengan progres akhir 1/1 selesai |

HASIL PRAKTIKUM DAN TUGAS

1. Tampilan aplikasi saat pengujian manual di perangkat fisik Android (OBINPVAUP7E6TCVW) menunjukkan kondisi awal kosong dengan validasi masukan kosong serta daftar tugas aktif setelah penambahan dan penandaan selesai.

![Kondisi awal dan validasi input kosong pada aplikasi Daftar Tugas](screenshots/w12-app-empty-validation.png)

![Daftar tugas aktif dengan satu tugas selesai pada perangkat Android](screenshots/w12-app-task-list.png)

2. Hasil pemeriksaan kualitas kode (flutter analyze dan dart format) serta eksekusi seluruh 30 unit test dan widget test (21 unit test dan 9 widget test) lulus tanpa error maupun warning.

- flutter analyze: No issues found!
- dart format --set-exit-if-changed lib test integration_test: Formatted 14 files (0 changed)
- test/is_valid_task_title_test.dart: 8 unit test lulus
- test/task_service_test.dart: 9 unit test asinkron dengan FakeTaskRepository lulus
- test/in_memory_task_repository_test.dart: 4 unit test repository dan model Task lulus
- test/task_page_widget_test.dart: 8 widget test lulus
- test/widget_test.dart: 1 smoke widget test TestingLabApp lulus

![Hasil flutter analyze, dart format, dan 30 unit serta widget test](screenshots/w12-analyze-unit-widget.png)

3. Hasil pengujian integrasi end-to-end pada perangkat fisik Android OBINPVAUP7E6TCVW menggunakan perintah flutter test integration_test/app_test.dart -d OBINPVAUP7E6TCVW -r expanded lulus seluruh langkah (1/1 passed).

![Hasil eksekusi integration test di perangkat Android OBINPVAUP7E6TCVW](screenshots/w12-integration-test.png)

4. Evaluasi cakupan pengujian dari file coverage/lcov.info yang dihasilkan oleh flutter test --coverage mencapai 191 dari 198 baris (96.5%).

| File | Baris Terjangkau | Persentase |
| --- | --- | --- |
| lib/data/in_memory_task_repository.dart | 20 / 20 | 100.0% |
| lib/domain/task.dart | 12 / 13 | 92.3% |
| lib/domain/task_service.dart | 16 / 16 | 100.0% |
| lib/is_valid_task_title.dart | 7 / 7 | 100.0% |
| lib/main.dart | 7 / 9 | 77.8% |
| lib/presentation/task_page.dart | 129 / 133 | 97.0% |
| Total Keseluruhan | 191 / 198 | 96.5% |

![Laporan cakupan kode dari coverage/lcov.info](screenshots/w12-coverage-report.png)

TEMUAN YANG BELUM TERSELESAIKAN

- Penyimpanan data pada aplikasi contoh testing_lab masih menggunakan InMemoryTaskRepository sehingga daftar tugas kembali kosong setelah aplikasi ditutup dan dibuka ulang. Jika dikembangkan ke tahap produksi, kontrak TaskRepository dapat diimplementasikan dengan penyimpanan lokal persisten seperti SQLite tanpa mengubah kode TaskService maupun UI.
- Dua baris yang belum terjangkau di lib/main.dart berasal dari fungsi entrypoint void main() yang hanya dijalankan saat integration test di perangkat, bukan saat flutter test --coverage.
- Empat baris di lib/presentation/task_page.dart merupakan cabang guard if (!mounted) return setelah proses await untuk mencegah pemanggilan setState pada widget yang sudah terlepas.

REFLEKSI

Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?

  Bug yang paling mudah terlewat tanpa pengujian adalah judul tugas yang hanya berisi spasi lolos disimpan sebagai tugas kosong, error dari repository yang diam-diam diubah menjadi daftar kosong sehingga pengguna mengira datanya memang tidak ada, serta kondisi UI yang gagal pulih setelah error saat tombol Coba lagi ditekan. Selain itu, perubahan kecil pada widget seperti penghapusan pengosongan TextEditingController setelah simpan atau ketidaksesuaian angka progres selesai sangat mudah muncul kembali sebagai regresi jika hanya diperiksa secara manual.

Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?

  Bagian yang perlu diganti dengan fake adalah TaskRepository sebagai lapisan sumber data. Dengan FakeTaskRepository, pengujian TaskService dan TaskPage tidak bergantung pada jaringan, waktu respons server, atau sisa data dari pengujian sebelumnya. Kita dapat mensimulasikan kondisi sukses, kegagalan jaringan atau penyimpanan, hingga status loading secara deterministik memakai Completer tanpa perlu jeda waktu tetap seperti Future.delayed, sehingga hasil pengujian selalu cepat dan konsisten di setiap eksekusi.

Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?

  Pengujian widget memeriksa perilaku komponen UI secara terisolasi dalam lingkungan test Flutter tanpa perlu membangun APK atau menjalankan perangkat, sehingga sangat cepat untuk memverifikasi berbagai kondisi seperti loading, error, retry, validasi input, dan perubahan state dengan data tiruan yang dikendalikan. Sebaliknya, pengujian integrasi menjalankan aplikasi secara utuh mulai dari main() hingga interaksi nyata pada perangkat Android fisik, sehingga memastikan seluruh lapisan mulai dari tema, konfigurasi repository nyata, input teks, sampai rendering widget bekerja bersama dengan benar di lingkungan pengguna sebenarnya.
