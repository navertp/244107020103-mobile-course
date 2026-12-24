TUJUAN

Minggu 8 adalah review tengah semester untuk merapikan alur kerja Git Flow, kualitas commit dan Pull Request, peer code review terstruktur, static analysis, dan verifikasi review AI pada project Minggu 5 sampai 7. Project utama yang direview dan diuji adalah campus_notify_re (hasil refactor Clean Architecture Minggu 7), dengan week5_offline_notes dan campus_notify sebagai pembanding baseline. Fokus utamanya bukan menambah fitur baru, melainkan memastikan fondasi kode bersih, gerbang mesin hijau, dan perilaku aplikasi tetap identik di perangkat Android.

FITUR UTAMA

- Alur Git Flow dengan branch develop sebagai target integrasi dan feature/week8-mid-review untuk kerja harian
- Pesan commit konvensional dengan format tipe(scope): deskripsi singkat
- Satu Pull Request kecil (93 baris pada 2 file) untuk menangani exception tak terduga saat login agar tombol Masuk tidak terkunci di state loading
- Peer code review terstruktur dengan pola observasi, dampak, dan usulan konkret beserta tindak lanjut pada commit terpisah
- Pemeriksaan mesin otomatis: flutter analyze, dart format --set-exit-if-changed ., flutter test, dan draf CI di ci/ci.yml
- Verifikasi review AI berbasis bukti grep dan unit test sebelum diterima atau ditolak

STACK TEKNOLOGI

- Flutter
- Dart
- flutter_riverpod
- go_router
- dio
- flutter_secure_storage
- firebase_core dan firebase_messaging
- flutter_local_notifications
- Git dan GitHub Actions

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project utama (cd 08-week-8-mid-project-review/campus_notify_re)
2. Unduh dependensi package (flutter pub get)
3. Jalankan aplikasi di perangkat fisik atau emulator (flutter run)
4. Periksa kualitas kode (flutter analyze)
5. Periksa format kode (dart format --set-exit-if-changed .)
6. Jalankan pengujian unit (flutter test)

Catatan login mock: gunakan email yang mengandung "@" (misalnya mahasiswa@example.com) dan kata sandi minimal 6 karakter (misalnya rahasia). Token FCM di halaman Home ditampilkan terpotong 12 karakter pertama.

MINI PROJECT

Lanjutkan repository portfolio Minggu 5 sampai 7 untuk membuktikan disiplin kolaborasi dan kesiapan paruh semester:

1. Audit riwayat Git, buat branch kerja dari develop, dan siapkan minimal 1 issue + 1 PR kecil yang ditindaklanjuti lewat review.

Audit riwayat Git dilakukan terhadap commit Minggu 1 sampai 7 (termasuk penulisan ulang 3 pesan commit buruk di docs/audit-riwayat-git.md dan docs/review-checklist.md). Perubahan kode dikerjakan di branch feature/week8-mid-review dari develop melalui 3 commit terpisah: 86754d5 (fix login fallback + test), de0e51f (persempit catch ke Exception), dan 7352be8 (perketat asersi test).

![Audit riwayat git log](screenshots/w8-audit-git-log.png)

![Audit daftar branch dan umur branch](screenshots/w8-audit-git-branch.png)

![Grafik commit branch kerja](screenshots/w8-commit-graph.png)

2. Sertakan template PR lengkap: masalah, solusi, cara uji, dan screenshot.

Teks issue #1 (Login macet di spinner saat penyimpanan token gagal) dan template PR #1 (fix(auth): tangani kegagalan login tak terduga + test) tersimpan di docs/issue-dan-pr.md lengkap dengan langkah reproduksi, perintah uji, Closes #1, dan daftar screenshot. Total diff kode hanya 93 baris (87 tambah, 6 hapus pada 2 file), di bawah batas 300 baris.

![Statistik diff dan perubahan kode PR kecil](screenshots/w8-pr-diff-stat.png)

3. Bukti mesin hijau: hasil flutter analyze, dart format, dan flutter test di README.

Seluruh pemeriksaan mesin pada campus_notify_re lulus: flutter analyze bersih (No issues found!), dart format --set-exit-if-changed . rapi (30 file, 0 berubah), dan flutter test lulus 35/35 test.

![Hasil analyze, format, dan test proyek utama](screenshots/w8-mesin-hijau.png)

4. Dokumentasikan prompt AI, tabel usulan-vs-keputusan-final, dan bukti penolakan atau penerimaan di docs/.

Prompt review AI, 5 temuan awal, bukti grep dan test, serta keputusan final (2 diterima, 3 ditolak atau ditunda) terdokumentasi di docs/ai-review-vs-keputusan.md.

![Prompt dan ringkasan temuan awal review AI](screenshots/w8-ai-review-prompt.png)

5. Push ke folder portfolio 08-week-8-mid-project-review/ dengan struktur docs/, README.md, dan screenshots/.

Struktur folder sudah lengkap berisi campus_notify_re/ (project utama), campus_notify/ dan week5_offline_notes/ (baseline pembanding), ci/ci.yml, docs/, screenshots/, dan README.md.

STATUS PARUH SEMESTER

Pengukuran baseline dilakukan pada ketiga project Minggu 5 sampai 7 sebelum perbaikan Minggu 8 diterapkan pada project utama.

| Project | Analyze | Format (lib test) | Test |
| --- | --- | --- | --- |
| week5_offline_notes (Minggu 5) | Bersih (No issues found!) | Merah (19 file belum rapi) | Hijau (5 test lulus) |
| campus_notify (Minggu 6) | 5 info (unnecessary_underscores, deprecated_member_use) | Merah (12 file belum rapi) | Hijau (26 test lulus) |
| campus_notify_re (Minggu 7, Project Utama) | Bersih (No issues found!) | Hijau (30 file, 0 berubah) | Hijau (35 test lulus) |

![Ringkasan baseline kualitas tiga project](screenshots/w8-baseline-mesin.png)

Hasil tiga grep sterilitas Clean Architecture pada campus_notify_re (presentation, domain dan core, serta DI) seluruhnya 0 temuan.

![Hasil tiga pencarian sterilitas Clean Architecture](screenshots/w8-sterilitas-grep.png)

PETA ISSUE DAN PR

| Issue | PR | Branch | Target | Status | Commit |
| --- | --- | --- | --- | --- | --- |
| #1 Login macet di spinner saat penyimpanan token gagal | #1 fix(auth): tangani kegagalan login tak terduga + test | feature/week8-mid-review | develop | Selesai dan lulus pemeriksaan mesin serta uji perangkat | 86754d5, de0e51f, 7352be8, c7430e2 |

Detail teks issue, template PR, dan langkah sinkronisasi GitHub ada di docs/issue-dan-pr.md.

AI PROMPT CHALLENGE

1. Prompt AI

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

2. Tabel usulan AI vs keputusan final

| Usulan AI | Keputusan final | Alasan |
| --- | --- | --- |
| Persempit catch (error) menjadi on Exception catch (error) | Diterima (de0e51f) | Mencegah Error pemrograman tertelan diam-diam, sementara kegagalan runtime tetap tertangani ramah |
| Perketat asersi pesan error dan repository.loginCalls pada test | Diterima (7352be8) | Pesan error dan jumlah pemanggilan repository adalah kontrak penting yang mudah rusak bila hanya dicek tidak null |
| Hapus validasi login ganda di AuthRepositoryImpl | Ditunda ke issue terpisah | Di luar ruang lingkup diff PR agar PR tetap kecil dan satu tujuan |
| Tampilkan jenis kegagalan internal ke pengguna | Ditolak | Detail penyimpanan internal tidak layak tampil di UI dan kegagalan domain sudah punya pesan Failure ramah |
| Ganti debugPrint dengan package logger baru | Ditolak | Nitpick style yang menambah dependency baru hanya untuk satu baris log |

3. AI Verification Checklist:
- Apakah temuan benar-benar ada? Ya, 2 temuan yang diterima dibuktikan lewat grep catch (error) di auth_providers.dart dan test yang gagal sebelum perbaikan
- Apakah usulan melanggar dependency rule? Tidak, seluruh perbaikan berada di layer presentation dan test, domain tetap murni Dart
- Apakah AI hanya nitpick style? Satu temuan nitpick (package logger) teridentifikasi dan ditolak
- Minimal 2 temuan benar dan minimal 1 ditolak dengan alasan? Terpenuhi, 2 diterima dengan bukti dan 3 ditolak atau ditunda dengan alasan tertulis di docs/ai-review-vs-keputusan.md

HASIL REFACTORING CHALLENGE

1. Terapkan seluruh komentar request changes dari review hingga lulus re-review. Dua temuan blocker (catch terlalu lebar dan asersi test lemah) telah diperbaiki pada commit de0e51f dan 7352be8 (rincian di docs/review-sejawat.md).

2. Pindahkan temuan style berulang ke otomatisasi: dart format --set-exit-if-changed . lulus 0 berubah dan draf workflow GitHub Actions disiapkan di ci/ci.yml untuk dipasang ke .github/workflows/ci.yml.

3. Perkecil PR besar (> 300 baris): tidak perlu dipecah karena PR sudah kecil (93 baris pada 2 file).

![Workflow CI dan verifikasi lokal seluruh langkah](screenshots/w8-ci-workflow.png)

HASIL REVIEW SEJAWAT

Lembar review terstruktur di docs/review-sejawat.md memuat 5 temuan (2 kebenaran, 1 arsitektur, 1 test, 1 keterbacaan) dengan pola observasi, dampak, dan usulan konkret. Dua temuan request changes sudah diselesaikan lewat commit de0e51f dan 7352be8 hingga berstatus Approve.

HASIL TEST

```text
flutter analyze -> No issues found! (ran in 21.9s)
dart format --set-exit-if-changed . -> Formatted 30 files (0 changed) in 0.13 seconds.
flutter test -> 00:03 +35: All tests passed!
```

Rincian 35 test lulus pada campus_notify_re:
- test/auth_provider_test.dart: 2 test
- test/auth_push_test.dart: 25 test
- test/login_test.dart: 3 test
- test/setup_push_test.dart: 4 test
- test/widget_test.dart: 1 test

HASIL APLIKASI

Pengujian langsung pada perangkat Android fisik (OBINPVAUP7E6TCVW) membuktikan perilaku aplikasi identik dengan akhir Minggu 7: guard mengarahkan ke halaman login, validasi menampilkan pesan AuthFailure tanpa Exception mentah, login valid membuka Home dengan FCM token terpotong 12 karakter, dan deep link /pengumuman/3 membuka halaman Pengumuman #3.

![Halaman login pada perangkat Android](screenshots/w8-app-login.png)

![Pesan error validasi login pada perangkat Android](screenshots/w8-app-login-error.png)

![Halaman Home dengan FCM token terpotong](screenshots/w8-app-home.png)

![Halaman detail Pengumuman #3 dari deep link](screenshots/w8-app-pengumuman.png)

REFLEKSI

Apa beda LGTM buta dengan approve yang bertanggung jawab? Apa risikonya bagi tim?

  LGTM buta berarti menyetujui PR tanpa membaca diff dengan teliti, tanpa menjalankan test, dan tanpa memahami dampak perubahan. Approve yang bertanggung jawab berarti reviewer sudah memeriksa alur sukses dan gagal, memastikan pemeriksaan mesin hijau, serta bisa menjelaskan alasan persetujuannya. Risiko LGTM buta adalah bug lolos ke develop, standar arsitektur rusak pelan-pelan, dan tanggung jawab menjadi kabur saat muncul masalah di produksi.

Kapan komentar wajib berstatus request changes, dan kapan cukup saran?

  Request changes wajib diberikan bila ada bug kebenaran yang merusak alur pengguna atau data, pelanggaran dependency rule, risiko keamanan, atau test yang belum membuktikan perilaku. Saran cukup dipakai untuk hal yang tidak menghalangi merge, seperti penamaan, penyederhanaan kode yang masih terbaca, atau perbaikan kecil yang bisa dicatat ke issue terpisah.

Bagian mana dari review AI yang Anda tolak atau sederhanakan, dan mengapa?

  Saya menolak dan menunda tiga dari lima usulan AI. Penghapusan validasi ganda di AuthRepositoryImpl ditunda ke issue terpisah agar diff PR tetap fokus pada satu tujuan. Usulan menampilkan jenis kegagalan internal ke pengguna ditolak karena detail penyimpanan internal tidak layak ditampilkan dan kegagalan domain sudah punya pesan ramah. Usulan mengganti debugPrint dengan package logger ditolak karena termasuk nitpick style yang menambah dependency baru hanya untuk satu baris log.

Satu hal konkret yang Anda perbaiki setelah review sejawat, apa dampaknya?

  Saya mempersempit blok catch (error) di AuthNotifier.login menjadi on Exception catch (error) pada commit de0e51f dan memperketat asersi pesan serta repository.loginCalls di test/auth_provider_test.dart pada commit 7352be8. Dampaknya, kegagalan runtime seperti error penyimpanan token tetap tertangani rapi tanpa mengunci tombol Masuk di loading, sementara bug pemrograman seperti StateError tetap terlihat saat pengembangan dan kontrak pesan UI terlindungi oleh unit test.
