REVIEW CHECKLIST MINGGU 8

Dokumen ini memuat dua bagian: (1) latihan menulis ulang pesan commit buruk
dari riwayat nyata, dan (2) penilaian kesiapan tengah semester untuk
`campus_notify_re` sebagai PROYEK_UTAMA.

1. PESAN COMMIT: SEBELUM DAN SESUDAH

Riwayat git tidak ditulis ulang. Tabel ini hanya latihan menulis pesan yang
lebih baik untuk tiga commit terburuk yang benar-benar ada di repository.

| Sebelum | Sesudah (usulan) | Alasan |
| --- | --- | --- |
| `f9764be push` | `feat(w4): tambah dashboard responsif dan aset` | `push` tidak memberi tahu apa pun. Commit ini menambah dashboard responsif, README, dan aset; tipe `feat` dan scope `w4` membuat tujuan commit terbaca. |
| `b21e8ed wip: week7 in progress` | `refactor(notes): ekstrak entity note dan kontrak repository` | `wip` bukan tipe baku dan tidak menjelaskan isi. Commit ini menambah `core/failures.dart`, entity `note.dart`, dan interface repository di domain. |
| `7ee7f37 feat: week6 push` | `feat(auth): tambah login mock, guard rute, dan FCM` | `feat` sudah benar, tetapi `week6 push` tidak menyebut fitur. Commit ini membawa fitur auth, guard rute, dan push notification sehingga scope `auth` lebih tepat. |

Catatan: pesan `push` dan `wip` di atas bukan pesan yang saya buat pada Minggu 8.
Keduanya berasal dari riwayat repository dan hanya dipakai sebagai bahan latihan
sesuai jobsheet. Riwayat asli tidak diubah.

2. KESIAPAN TENGAH SEMESTER PROYEK_UTAMA

PROYEK_UTAMA: `campus_notify_re` (project hasil refactor Clean Architecture
Minggu 7). Alasan: satu-satunya subfolder Minggu 8 yang memiliki
`lib/features/*/domain`, `lib/features/*/data`, dan
`lib/features/*/presentation` untuk lebih dari satu fitur (`auth` dan
`announcements`).

| Item | Status | Bukti nyata |
| --- | --- | --- |
| Struktur feature-first pada PROYEK_UTAMA | Lulus | Pencarian sterilitas S1, S2, S3 di bawah: nol hasil. Ada 5 file presentation dan 7 file domain di `lib/features`. |
| `flutter analyze` bersih | Lulus | `No issues found!` pada `campus_notify_re`. |
| `dart format --set-exit-if-changed .` rapi | Lulus | `Formatted 30 files (0 changed)` dengan exit code 0. |
| `flutter test` hijau | Lulus | `+35: All tests passed!` (33 test baseline + 2 test baru pada `auth_provider_test.dart`). |
| PR kecil dan commit jelas | Lulus | Perubahan perilaku 93 baris (87 tambah, 6 hapus) pada 2 file, di bawah batas 300 baris. Log commit di bagian 2.2. |
| README, screenshot, dan cara menjalankan lengkap | Lulus | `README.md` memuat status paruh semester, peta issue/PR, cara menjalankan, dan 13 screenshot tervalidasi di `screenshots/`. |
| Semua komentar review ditindaklanjuti | Lulus | 2 temuan `request changes` dan 1 saran keterbacaan diselesaikan pada commit `de0e51f` dan `7352be8` (`docs/review-sejawat.md`). |
| Aplikasi identik dengan akhir Minggu 7 | Lulus | Diverifikasi langsung pada perangkat Android fisik (`OBINPVAUP7E6TCVW`): login, validasi error, home + FCM token terpotong, dan deep link `/pengumuman/3` (`w8-app-*.png`). |

2.1 Tiga pencarian sterilitas Minggu 7

Dijalankan dari folder `campus_notify_re`:

```
# S1. Presentation steril dari akses data mentah
Get-ChildItem lib\features -Recurse -File -Filter *.dart |
  Where-Object { $_.FullName -match '\\presentation\\' } |
  Select-String -Pattern 'Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode'
# hasil: kosong

# S2. Domain dan core steril dari framework/package
Get-ChildItem lib\features -Recurse -File -Filter *.dart |
  Where-Object { $_.FullName -match '\\domain\\' } |
  Select-String -Pattern "import 'package:(flutter|dio|sqflite|firebase)"
Get-ChildItem lib\core -Recurse -File -Filter *.dart |
  Select-String -Pattern "import 'package:(flutter|dio|sqflite|firebase)"
# hasil: kosong

# S3. Presentation tidak menginstansiasi repository/Dio sendiri
Get-ChildItem lib\features -Recurse -File -Filter *.dart |
  Where-Object { $_.FullName -match '\\presentation\\' } |
  Select-String -Pattern 'Repository\(|Dio\(BaseOptions'
# hasil: kosong
```

Ketiga pencarian menghasilkan nol baris. Ini hanya membuktikan arah dependensi
secara statis, bukan menjamin aplikasi berjalan; uji manual tetap wajib.

2.2 Log commit pada branch kerja

```
$ git log --oneline fee0327..HEAD
7352be8 test(auth): perketat asersi kegagalan login
de0e51f refactor(auth): batasi tangkapan exception login
86754d5 fix(auth): tangani kegagalan login tak terduga + test
```

Commit dokumen dan CI ditambahkan setelah baris di atas dan tidak mengubah kode
aplikasi. Tidak ada commit langsung ke `main` atau `develop` dari sesi ini;
semua commit berada di `feature/week8-mid-review`.

3. STATUS TIGA PROJECT (HASIL TAHAP BASELINE)

Diukur sebelum PROYEK_UTAMA diubah. Perintah `dart format .` gagal dijalankan
pada `week5_offline_notes` dan `campus_notify` karena artefak `build/` berisi
path yang sudah tidak ada (`PathNotFoundException`), sehingga pemeriksaan format
dijalankan pada `lib test`. Semua angka di bawah apa adanya, termasuk yang merah.

| Project | Analyze | Format | Test |
| --- | --- | --- | --- |
| `week5_offline_notes` | Bersih, `No issues found!` | Merah: 19 file belum rapi (exit 1) | Hijau: 5 test lulus |
| `campus_notify` (Minggu 6) | 5 info: 3 `unnecessary_underscores`, 2 `deprecated_member_use` pada `getToken`/`onTokenRefresh` | Merah: 12 dari 13 file belum rapi | Hijau: 26 test lulus |
| `campus_notify_re` (PROYEK_UTAMA, Minggu 7) | Bersih | Hijau: 29 file, 0 berubah | Hijau: 33 test lulus |

Project selain PROYEK_UTAMA tidak diperbaiki. `flutter pub get` tidak mengubah
`pubspec.lock` ketiganya (dibuktikan dengan `git status --short` dan
`git diff --stat` yang kosong untuk folder Minggu 8 setelah baseline).

4. DEFINISI SELESAI DARI JOBSHEET

Kutipan: "Mid review lolos bila: aplikasi berjalan identik dengan akhir Minggu 7,
tiga pemeriksaan mesin hijau, minimal 1 PR kecil per pasangan sudah di-merge via
review, dan README memuat status paruh semester + peta issue/PR."

Status saat ini: seluruh kriteria lokal dan verifikasi perangkat telah terpenuhi.
Tiga pemeriksaan mesin hijau (`flutter analyze`, `dart format`, `flutter test`),
aplikasi terbukti berjalan identik pada perangkat Android fisik, seluruh komentar
review ditindaklanjuti (`de0e51f`, `7352be8`), dan README memuat status paruh
semester, peta issue/PR, serta seluruh bukti screenshot. Sinkronisasi remote
(push branch `develop` / `feature/week8-mid-review`, buka PR GitHub, dan pasang
`ci/ci.yml` ke `.github/workflows/ci.yml`) siap dilakukan pemilik repository.
