ISSUE DAN PULL REQUEST

Dokumen ini mencatat pemilihan kandidat perubahan kecil, bukti ukuran PR, teks
issue dan template PR lengkap, peta branch/commit, serta panduan aktivasi CI
untuk proyek utama `campus_notify_re`.

1. TIGA KANDIDAT PERUBAHAN KECIL

Ketiganya ditemukan dari membaca kode PROYEK_UTAMA. Syarat yang dipakai: satu
tujuan, maksimal 300 baris, ada test tanpa Firebase/SQLite/Dio sungguhan, dan
tidak melanggar dependency rule.

| Kandidat | Masalah | Kenapa dipilih atau ditolak |
| --- | --- | --- |
| A. Login yang melempar exception meninggalkan state loading (DIPILIH) | `AuthNotifier.login` tidak menangkap exception dari repository. Bila secure storage gagal, spinner berhenti berputar hanya jika aplikasi di-restart; tombol Masuk tetap nonaktif dan tidak ada pesan. | Dipilih: bug nyata dan terlihat pengguna, jalur error belum teruji, perbaikan kecil (14 baris kode), dan bisa diuji dengan repository palsu tanpa Firebase. |
| B. Langganan `onTokenRefresh` di `SetupPush` tidak pernah dibatalkan | Setiap `setup()` dipanggil, stream listener bertambah dan tidak pernah di-`cancel`, sehingga registrasi token bisa berulang dan listener bocor. | Ditolak untuk PR ini: perbaikan menyentuh kontrak `PushGateway`/`SetupPush` dan siklus hidup notifier, sehingga diff dan risikonya lebih besar dari satu perbaikan kecil. Layak jadi issue terpisah. |
| C. `routeFromMessage` menerima rute berisi spasi | Payload `route: ' pengumuman/3 '` menghasilkan `/ pengumuman/3 ` dan GoRouter gagal navigasi. | Ditolak untuk PR ini: belum ada bukti payload nyata membawa spasi, dan masalahnya lebih tepat diselesaikan bersama validasi payload notifikasi. Dicatat sebagai kandidat berikutnya. |

Yang diimplementasikan hanya kandidat A.

2. BUKTI UKURAN PR

```
$ git diff --stat develop..feature/week8-mid-review -- 08-week-8-mid-project-review/campus_notify_re
 .../presentation/providers/auth_providers.dart     | 20 ++++--
 .../campus_notify_re/test/auth_provider_test.dart  | 73 ++++++++++++++++++++++
 2 files changed, 87 insertions(+), 6 deletions(-)
```

Total 93 baris berubah pada 2 file (jauh di bawah batas 300 baris). Karena tidak
melebihi batas, pemecahan menjadi beberapa PR tidak diperlukan.

3. TEKS ISSUE SIAP TEMPEL

Judul: `Login macet di spinner saat penyimpanan token gagal`

```
Masalah
AuthNotifier.login memanggil repository tanpa menangani exception. Bila
FlutterSecureStorage gagal menulis token (misalnya platform channel error),
exception bocor ke UI, state tetap AsyncLoading, tombol Masuk nonaktif, dan
tidak ada pesan ke pengguna. Satu-satunya jalan keluar adalah menutup aplikasi.

Langkah reproduksi
1. Jalankan flutter test test/auth_provider_test.dart pada commit 86754d5^.
2. Test "exception saat login tidak meninggalkan state loading" gagal karena
   Exception: secure storage tidak tersedia dilempar ke pemanggil.
3. Di aplikasi, kondisi ini setara dengan kegagalan penyimpanan token saat
   menekan tombol Masuk: spinner tidak pernah selesai.

Kriteria selesai
- Exception saat login ditangkap di presentation, bukan dibiarkan bocor.
- State kembali ke AsyncData(false) dan spinner berhenti.
- Pesan ramah "Login tidak dapat diproses. Coba lagi." tampil di halaman login.
- Ada test yang membuktikan state tidak tertinggal di loading.
- flutter analyze bersih, dart format rapi, flutter test hijau.
```

4. TEMPLATE PR TERISI

Judul: `fix(auth): tangani kegagalan login tak terduga + test`

```
Masalah
Bila repository login melempar exception (secure storage gagal), exception
bocor ke UI dan state tetap loading. Pengguna melihat spinner tanpa pesan dan
tidak bisa mencoba lagi.

Solusi
- Bungkus pemanggilan Login di AuthNotifier.login dengan penanganan exception.
- Kembalikan state ke AsyncData(false) dan pesan ramah bahasa Indonesia.
- Tambah test yang mereproduksi kegagalan sebelum perbaikan.
- Persempit tangkapan menjadi Exception agar bug pemrograman tetap terlihat.

Cara uji
1. flutter test test/auth_provider_test.dart
2. flutter analyze
3. dart format --set-exit-if-changed .
4. flutter test

Closes #1

Screenshot
- w8-mesin-hijau.png (analyze, format, test)
- w8-pr-diff-stat.png (diff 93 baris pada 2 file)
- w8-ci-workflow.png (draf CI dan verifikasi lokal)
- w8-app-login.png, w8-app-login-error.png, w8-app-home.png, w8-app-pengumuman.png
```

5. PETA ISSUE DAN PR

| Issue | PR | Branch | Target | Status | Commit |
| --- | --- | --- | --- | --- | --- |
| #1 Login macet di spinner saat penyimpanan token gagal | #1 fix(auth): tangani kegagalan login tak terduga + test | `feature/week8-mid-review` | `develop` | Siap review dan merge ke `develop` (terverifikasi lokal + perangkat Android) | `86754d5`, `de0e51f`, `7352be8`, `c7430e2` |

Rincian pemetaan commit pada branch kerja:

| Item | Nilai |
| --- | --- |
| Branch kerja | `feature/week8-mid-review` |
| Target branch | `develop` (baseline `fee0327`) |
| Commit perbaikan inti | `86754d5` (`fix(auth): tangani kegagalan login tak terduga + test`) |
| Commit tindak lanjut review | `de0e51f` (`refactor(auth): batasi tangkapan exception login`), `7352be8` (`test(auth): perketat asersi kegagalan login`) |
| Commit CI | `c7430e2` (`ci: draf workflow verifikasi`) |
| Commit dokumentasi | `8a24272` (`docs: laporan minggu 8`), `6c833a3` (`docs: koreksi jumlah file format`) |

6. PERPINDAHAN DRAF CI

Draf ada di `08-week-8-mid-project-review/ci/ci.yml`. File ini tidak boleh
dijalankan dari dalam folder Minggu 8. Pindahkan ke
`.github/workflows/ci.yml` di root repository, lalu hapus folder `ci/` bila
sudah tidak diperlukan. Isi draf sudah memakai path relatif yang benar:

```
REL_PATH = 08-week-8-mid-project-review/campus_notify_re
```

Konsekuensinya: trigger hanya berjalan untuk PR yang menyentuh folder project
tersebut, dan semua langkah berjalan dari folder itu.

7. RUNBOOK UNTUK PEMILIK PROJECT

Jalankan berurutan. Perintah yang mengubah remote (push) dan GitHub hanya
dilakukan oleh Anda, bukan oleh agen.

7.1 Ganti nama branch bila ingin slug yang lebih spesifik

```
git branch -m feature/auth-login-fallback
```

7.2 Push branch dan buat issue

```
git push -u origin feature/auth-login-fallback
```

Buat issue di GitHub dengan teks bagian 3, catat nomor issue (misalnya `#1`), lalu sesuaikan pada template PR.

7.3 Buka PR ke develop

Buka PR dari `feature/auth-login-fallback` ke `develop`, tempel isi bagian 4,
lampirkan screenshot, dan pastikan referensi `Closes #1` (atau nomor issue terkait) terisi.

7.4 Pasang CI

Pindahkan `08-week-8-mid-project-review/ci/ci.yml` ke
`.github/workflows/ci.yml` di root repository, commit di branch yang sama
dengan pesan `ci: pasang workflow verifikasi`, lalu push. Tunggu pemeriksaan
hijau.

7.5 Tukar review dengan pasangan

Minta pasangan menjalankan `flutter pub get`, `flutter analyze`, `dart format
--set-exit-if-changed .`, dan `flutter test` di branch Anda, lalu membaca diff.
Isi lembar review di `docs/review-sejawat.md`.

7.6 Tindak lanjuti review

Untuk setiap komentar `request changes`: perbaiki, commit terpisah, push, lalu
minta re-review. Jangan merge selama status masih request changes.

7.7 Merge dan bersihkan branch

Setelah approve dan CI hijau: squash merge ke `develop`, pastikan issue tertutup
otomatis, lalu hapus branch remote dan lokal. Perbarui tabel peta issue/PR dan
screenshot `w8-pr-merged.png`.

7.8 Peringatan sebelum commit

Working tree root repository saat ini juga memuat perubahan Minggu 7 yang belum
di-commit dan dua file `.log`. Jangan pakai `git add .`. Tambahkan hanya path
Minggu 8 secara eksplisit, misalnya:

```
git add -- 08-week-8-mid-project-review/campus_notify_re
git add -- 08-week-8-mid-project-review/docs
```
