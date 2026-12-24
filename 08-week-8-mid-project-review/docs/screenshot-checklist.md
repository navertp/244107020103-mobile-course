CHECKLIST SCREENSHOT DAN UJI MANUAL MINGGU 8

Seluruh file bukti disimpan di `08-week-8-mid-project-review/screenshots/`
dengan nama file yang sama persis seperti yang ditautkan pada `README.md`.

A. DAFTAR SCREENSHOT TERVERIFIKASI

| No | Nama file | Isi bukti | Sumber | Bagian README |
| --- | --- | --- | --- | --- |
| 1 | `w8-audit-git-log.png` | Output `git log --oneline -15` audit riwayat commit | Terminal | Praktikum 1 / Audit Git |
| 2 | `w8-audit-git-branch.png` | Output `git branch -a` dan umur branch (`git for-each-ref`) | Terminal | Praktikum 1 / Audit Git |
| 3 | `w8-commit-graph.png` | Grafik commit `main`, `develop`, dan `feature/week8-mid-review` | Terminal | Mini Project / Branching |
| 4 | `w8-pr-diff-stat.png` | Ukuran diff PR kecil (`2 files changed, 87+, 6-`, 93 baris < 300) dan potongan perubahan `auth_providers.dart` | Terminal | Mini Project / PR Kecil |
| 5 | `w8-baseline-mesin.png` | Ringkasan baseline `analyze`, `format`, dan `test` pada 3 proyek (Minggu 5, 6, 7) | Terminal | Status Paruh Semester |
| 6 | `w8-mesin-hijau.png` | Output `flutter analyze` (0 issues), `dart format --set-exit-if-changed .` (0 changed), dan `flutter test` (+35 passed) | Terminal | Hasil Test & Kualitas Mesin |
| 7 | `w8-sterilitas-grep.png` | Hasil tiga grep sterilitas (presentation, domain/core, DI) semuanya 0 temuan | Terminal | Status Paruh Semester |
| 8 | `w8-ai-review-prompt.png` | Prompt AI Challenge dan ringkasan 5 temuan awal AI | Terminal | AI Prompt Challenge |
| 9 | `w8-ci-workflow.png` | Isi `ci/ci.yml` dan hasil verifikasi gerbang CI secara lokal | Terminal | Refactoring Challenge / CI |
| 10 | `w8-app-login.png` | Halaman login `campus_notify_re` pada perangkat Android fisik | Android (`OBINPVAUP7E6TCVW`) | Hasil Aplikasi |
| 11 | `w8-app-login-error.png` | Pesan `AuthFailure` ramah pengguna saat login tidak valid (tanpa spinner macet) | Android (`OBINPVAUP7E6TCVW`) | Hasil Aplikasi |
| 12 | `w8-app-home.png` | Halaman Home menampilkan `FCM token (terpotong)` 12 karakter + elipsis | Android (`OBINPVAUP7E6TCVW`) | Hasil Aplikasi |
| 13 | `w8-app-pengumuman.png` | Halaman tujuan deep link `/pengumuman/3` (`Pengumuman #3`) | Android (`OBINPVAUP7E6TCVW`) | Hasil Aplikasi |

B. LANGKAH UJI MANUAL 5 MENIT (PROYEK_UTAMA)

Pengujian dijalankan langsung pada perangkat Android fisik `OBINPVAUP7E6TCVW`
menggunakan `08-week-8-mid-project-review/campus_notify_re`:

1. Bersihkan data aplikasi dan jalankan `flutter run -d OBINPVAUP7E6TCVW`. Guard GoRouter langsung mengarahkan ke `/login` (`w8-app-login.png`).
2. Login tidak valid (email tanpa `@`, kata sandi 5 karakter): pesan `Email tidak valid. Sertakan tanda @.` tampil tanpa teks `Exception:` dan tombol Masuk kembali aktif (`w8-app-login-error.png`).
3. Login valid (`mahasiswa@example.com`, `rahasia`): berpindah ke halaman `Campus Notify`, izin notifikasi diberikan, kartu `FCM token (terpotong)` menampilkan 12 karakter pertama + elipsis (`w8-app-home.png`), dan log menampilkan `[FCM] subscribed: pengumuman-kampus`.
4. Deep link `/pengumuman/3`: membuka halaman `Pengumuman #3` dengan konten `Isi pengumuman 3` (`w8-app-pengumuman.png`), perilaku identik dengan akhir Minggu 7.
