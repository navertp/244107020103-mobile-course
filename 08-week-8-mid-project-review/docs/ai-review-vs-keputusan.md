AI REVIEW VS KEPUTUSAN

Dokumen ini menyimpan prompt, output awal, verifikasi, dan keputusan final atas
review AI untuk PR `fix(auth): tangani kegagalan login tak terduga + test`.

Keterbatasan yang harus dinyatakan terbuka: penulis kode dan reviewer pada sesi
ini adalah model yang sama. Karena itu review ini bukan pengganti review
pasangan. Tujuannya melatih verifikasi: setiap temuan harus punya bukti, dan
temuan yang salah harus ditolak.

1. PROMPT (DISALIN PERSIS DARI JOBSHEET)

```
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

Ruang lingkup yang dibaca reviewer: `git diff fee0327..HEAD --
08-week-8-mid-project-review/campus_notify_re`, file yang tersentuh
(`auth_providers.dart`, `auth_provider_test.dart`), serta file terkait
(`login.dart`, `auth_repository_impl.dart`, `login_page.dart`). Catatan: project
ini memakai mock repository dan secure storage, bukan SQLite; konteks SQLite
tidak relevan untuk diff ini dan tidak dipaksakan.

2. OUTPUT AWAL AI (5 TEMUAN)

Temuan 1 (level saran)
`AuthNotifier.login` memakai `catch (error)` sehingga ikut menelan `Error`
pemrograman (misalnya null check gagal) dan menyamarkannya sebagai kegagalan
pengguna. Usul:

```dart
} on Exception catch (error) {
```

Temuan 2 (level saran)
Test baru hanya memeriksa `message` tidak null, tidak memeriksa pesan yang
diharapkan dan tidak memastikan repository dipanggil tepat sekali. Usul:

```dart
expect(message, 'Login tidak dapat diproses. Coba lagi.');
expect(repository.loginCalls, 1);
```

Temuan 3 (level saran, arsitektur)
Validasi login ditulis dua kali: di `Login` (domain) dan di
`AuthRepositoryImpl.login` (data). Sumber kebenaran ganda berisiko berbeda
aturan. Usul: hapus validasi di data dan percayakan pada use case.

Temuan 4 (level saran, UX)
Pesan "Login tidak dapat diproses. Coba lagi." terlalu generik. Usul: tampilkan
jenis kegagalan, misalnya penyimpanan token atau jaringan.

Temuan 5 (level nitpick style)
`debugPrint` sebaiknya diganti logger terstruktur. Usul: tambahkan package
logger.

3. VERIFIKASI SETIAP TEMUAN

| No | Temuan | Bukti | Klasifikasi |
| --- | --- | --- | --- |
| 1 | `catch (error)` menangkap semua objek | `Select-String -Pattern 'catch \(error\)'` menemukan `auth_providers.dart:36`. | Benar, diterapkan |
| 2 | Asersi test lemah | Sebelum perbaikan, `Select-String -Pattern 'Login tidak dapat diproses|loginCalls'` pada test baru tidak menemukan apa pun, padahal pesan itu satu-satunya kontrak ke UI. | Benar, diterapkan |
| 3 | Validasi ganda | `auth_repository_impl.dart:17` memeriksa `email.contains('@')` dan `password.length < 6`; `login.dart:14` dan `login.dart:20` memeriksa aturan yang sama. | Benar secara fakta, tetapi di luar diff dan bukan regresi PR ini. Ditunda |
| 4 | Pesan terlalu generik | Pesan generik memang ada di `auth_providers.dart`. Namun kegagalan domain yang diketahui sudah membawa pesan spesifik lewat `Failure.message`; hanya kegagalan tak terduga yang memakai pesan generik. | Salah sebagai blocker; ditolak |
| 5 | Ganti `debugPrint` dengan logger | `debugPrint(` dipakai 5 kali di `lib`, mengikuti konvensi project dan tanpa package tambahan. | Nitpick style; ditolak (formatter/CI tidak menangani ini, tetapi menambah dependency hanya untuk satu baris tidak sepadan) |

Bukti test gagal sebelum perbaikan (temuan 2 dan bug aslinya):

```
00:00 +0 -1: exception saat login tidak meninggalkan state loading [E]
  Exception: secure storage tidak tersedia
  test\auth_provider_test.dart 19:5
  package:campus_notify/features/auth/presentation/providers/auth_providers.dart 30:10
```

Setelah perbaikan:

```
00:00 +2: All tests passed!
```

4. KEPUTUSAN FINAL

| Usulan AI | Keputusan final | Alasan |
| --- | --- | --- |
| Persempit `catch` menjadi `on Exception` | Diterima, commit `de0e51f` | `PlatformException` dan kegagalan I/O adalah `Exception`; `Error` tetap harus terlihat saat development. Perilaku sukses tidak berubah. |
| Perketat asersi test | Diterima, commit `7352be8` | Pesan dan jumlah panggilan adalah kontrak yang mudah rusak diam-diam. Test lama hanya membuktikan "tidak null". |
| Hapus validasi ganda di data layer | Ditolak untuk PR ini | Bukan bagian diff, menyentuh perilaku data layer, dan repository mock dipakai untuk demo. Dicatat sebagai kandidat issue terpisah agar PR tetap satu tujuan. |
| Tampilkan jenis kegagalan pada pesan | Ditolak | Detail internal (nama exception, penyimpanan) tidak layak ditampilkan ke pengguna. Kegagalan yang dikenal sudah punya pesan ramah dari domain. |
| Tambah package logger | Ditolak | Melanggar batasan tanpa paket baru dan tidak sepadan untuk satu baris log. `debugPrint` sudah konvensi project. |

Temuan yang diterapkan seluruhnya berjumlah 2 dan temuan yang ditolak berjumlah 3. Semua keputusan didukung bukti grep, hasil test, dan batasan ruang lingkup PR.

5. AI VERIFICATION CHECKLIST

| Pertanyaan jobsheet | Jawaban berdasarkan bukti |
| --- | --- |
| Apakah temuan benar-benar ada? | Temuan 1 dan 2 dibuktikan dengan grep dan test yang gagal sebelum perbaikan. Temuan 3 dibuktikan dengan nomor baris di dua file. Temuan 4 dan 5 benar sebagai observasi, tetapi bukan masalah yang layak diperbaiki di PR ini. |
| Apakah usulan melanggar dependency rule? | Tidak. Kedua usulan yang diterima berada di presentation dan test. Tidak ada usulan yang memindahkan Flutter/Dio ke domain. Usulan 3 menyentuh data layer, bukan arah dependensi. |
| Apakah AI hanya nitpick style? | Satu temuan (logger) memang nitpick dan ditolak. Dua temuan lain adalah kebenaran dan kualitas test, bukan style. |
| Minimal 2 temuan terbukti benar dan minimal 1 ditolak dengan alasan? | Terpenuhi: 2 diterima dengan bukti, 3 ditolak atau ditunda dengan alasan tertulis. |
| Keputusan final dan alasan teknis? | Ada di tabel bagian 4. Keputusan boleh berbeda dari AI dan dijelaskan per baris. |
