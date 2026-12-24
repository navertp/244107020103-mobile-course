REVIEW SEJAWAT DAN TINDAK LANJUT CODE REVIEW

Dokumen ini mencatat hasil code review terstruktur untuk PR kecil
`fix(auth): tangani kegagalan login tak terduga + test` pada branch
`feature/week8-mid-review` (target `develop`) serta lembar review checklist
sesuai format Praktikum 2 (pola observasi, dampak, usulan konkret).

A. TINDAK LANJUT KOMENTAR REVIEW YANG DITERIMA

Setiap komentar pada PR ditindaklanjuti dalam commit terpisah sebelum status
disetujui.

| Komentar | Jenis | Level | Status | Commit perbaikan |
| --- | --- | --- | --- | --- |
| `AuthNotifier.login` memakai `catch (error)` yang ikut menangkap `Error` pemrograman (misalnya `StateError` atau `TypeError`), bukan hanya `Exception` runtime. | Kebenaran | Request changes | Selesai | `de0e51f` |
| Test `auth_provider_test.dart` hanya memeriksa `message != null` tanpa memverifikasi teks pesan kontrak UI dan jumlah panggilan repository (`loginCalls == 1`). | Test | Request changes | Selesai | `7352be8` |
| Validasi email dan panjang kata sandi ditulis dua kali di `Login` (domain) dan `AuthRepositoryImpl` (data). | Arsitektur | Saran | Ditunda ke issue terpisah agar diff PR tetap fokus pada satu perbaikan (< 300 baris) | - |
| Pertimbangkan menambahkan komentar singkat pada blok `on Exception catch` agar alasan fallback `AsyncData(false)` mudah dipahami pembaca baru. | Keterbacaan | Saran | Selesai | `de0e51f` |

B. LEMBAR REVIEW TERSTRUKTUR (POLA OBSERVASI, DAMPAK, USULAN KONKRET)

Checklist review mencakup minimal 2 temuan kebenaran, 1 temuan arsitektur,
1 temuan test, dan 1 saran keterbacaan pada proyek `campus_notify_re`.

| No | Jenis | Observasi | Dampak | Usulan konkret | Level |
| --- | --- | --- | --- | --- | --- |
| 1 | Kebenaran | `lib/features/auth/presentation/providers/auth_providers.dart` baris 36 awalnya memakai `catch (error)` tanpa batas tipe. | Bug pemrograman (`TypeError`, `StateError`) tertelan dan disamarkan sebagai pesan error login biasa sehingga sulit dideteksi saat pengembangan. | Ubah menjadi `on Exception catch (error)` agar hanya kegagalan runtime/platform yang ditangani sebagai fallback UI. | Request changes |
| 2 | Kebenaran | `lib/features/announcements/domain/usecases/setup_push.dart` baris 29 mendaftarkan listener `_gateway.onTokenRefresh.listen(...)` tanpa menyimpan atau membatalkan `StreamSubscription`. | Jika `SetupPush.call()` dipanggil ulang dalam sesi yang sama, listener bisa menumpuk dan memicu pendaftaran token berulang. | Simpan `StreamSubscription` di notifier atau kembalikan handle pembatalan pada issue perbaikan berikutnya agar siklus hidup listener terkontrol. | Saran |
| 3 | Arsitektur | `lib/features/auth/data/repositories/auth_repository_impl.dart` baris 17 mengulang validasi `!email.contains('@') || password.length < 6` yang sudah ada di `lib/features/auth/domain/usecases/login.dart` baris 14 dan 20. | Sumber kebenaran aturan bisnis menjadi ganda antara layer domain dan data, berisiko tidak sinkron saat aturan berubah. | Jadikan `Login` di domain sebagai satu-satunya pemilik validasi aturan bisnis, lalu sederhanakan repository data pada issue refactoring terpisah. | Saran |
| 4 | Test | `test/auth_provider_test.dart` versi awal (`86754d5`) tidak memeriksa teks persis `Login tidak dapat diproses. Coba lagi.` maupun jumlah panggilan `repository.loginCalls`. | Regresi pada pesan error atau pemanggilan ganda ke repository bisa lolos tanpa membuat test gagal. | Tambahkan `expect(message, 'Login tidak dapat diproses. Coba lagi.')` dan `expect(repository.loginCalls, 1)`. | Request changes |
| 5 | Keterbacaan | `lib/features/auth/presentation/providers/auth_providers.dart` belum menjelaskan alasan kenapa `state` direset ke `AsyncData(false)` alih-alih `AsyncError`. | Reviewer atau pengembang berikutnya bisa mengira reset ke `AsyncData(false)` adalah bug karena tidak memakai `AsyncError`. | Tambahkan komentar satu baris yang menjelaskan bahwa error login ditampilkan sebagai pesan inline di `LoginPage` agar tombol Masuk tetap dapat ditekan ulang tanpa merusak guard router. | Saran |

Keputusan awal review: Request changes (2 blocker pada temuan 1 dan 4).

Keputusan akhir setelah re-review: Approve.

Alasan keputusan: kedua temuan blocker sudah diperbaiki pada commit `de0e51f`
dan `7352be8`, tidak ada pelanggaran dependency rule (tiga grep sterilitas 0
temuan), seluruh pemeriksaan mesin hijau (`flutter analyze` 0 issues,
`dart format --set-exit-if-changed .` 0 changed, `flutter test` 35/35 lulus),
dan perilaku aplikasi telah diverifikasi langsung di perangkat Android fisik.
