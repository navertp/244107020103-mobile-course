CHECKLIST SCREENSHOT DAN UJI MANUAL

Semua screenshot disimpan di folder screenshots/ pada root 07-week-7-clean-architecture. Nama file harus sama persis dengan yang dipakai di README.

A. DAFTAR SCREENSHOT

| No | Nama file | Apa yang diambil | Cara mengambil | Bagian README | Sebelum/Sesudah |
| --- | --- | --- | --- | --- | --- |
| 1 | p1-struktur-sebelum.png | Pohon lib/ sebelum refactor (data, providers, pages, messaging, features/notes). | PowerShell: `tree /F lib` di campus_notify sebelum refactor, atau screenshot panel Explorer VS Code. | MINI PROJECT butir 1 dan audit | Sebelum |
| 2 | p1-baseline-test.png | Output flutter test baseline: 26 test lulus. | Jalankan `flutter test` pada kode sebelum refactor, screenshot bagian akhir "All tests passed!". | MINI PROJECT butir 4 | Sebelum |
| 3 | p1-git-snapshot.png | Riwayat commit snapshot sebelum refactor. | Terminal: `git log --oneline -3`; pastikan commit snapshot terlihat. | Catatan snapshot pada audit | Sebelum |
| 4 | p1-grep-1-jaringan-db.png | Pencarian 1 Praktikum 1: 0 temuan (widget tidak menyentuh jaringan/database). | Jalankan perintah pencarian 1 di bagian B audit, screenshot perintah + output kosong. | MINI PROJECT butir 2 | Sebelum |
| 5 | p1-grep-2-logika-bisnis.png | Pencarian 2 Praktikum 1: 0 temuan (tidak ada DateFormat/jsonDecode). | Jalankan perintah pencarian 2, screenshot perintah + output kosong. | MINI PROJECT butir 2 | Sebelum |
| 6 | p1-grep-3-di-bocor.png | Pencarian 3 Praktikum 1: 1 temuan AuthRepository() di auth_provider.dart baris 7. | Jalankan perintah pencarian 3, screenshot baris temuan. | MINI PROJECT butir 2 | Sebelum |
| 7 | before-login.png | Halaman login sebelum refactor. | Jalankan aplikasi versi sebelum refactor, buka layar login, screenshot HP. | MINI PROJECT butir 3 | Sebelum |
| 8 | before-login-error.png | Pesan error login tidak valid sebelum refactor. | Isi email tanpa @ atau kata sandi < 6, tekan Masuk, screenshot pesan error. | MINI PROJECT butir 3 | Sebelum |
| 9 | before-home.png | Halaman home + FCM token terpotong sebelum refactor. | Login valid, tunggu izin notifikasi, screenshot kartu token. | MINI PROJECT butir 3 | Sebelum |
| 10 | before-pengumuman.png | Halaman /pengumuman/3 sebelum refactor. | Dari home, buka deep link atau kirim notifikasi dengan data route /pengumuman/3. | MINI PROJECT butir 3 | Sebelum |
| 11 | after-login.png | Halaman login sesudah refactor (tampilan sama). | Jalankan aplikasi hasil refactor, buka layar login, screenshot HP. | MINI PROJECT butir 3 | Sesudah |
| 12 | after-login-error.png | Pesan Failure login sesudah refactor. | Coba email tanpa @ dan kata sandi < 6; screenshot pesan "Email tidak valid. Sertakan tanda @." atau "Kata sandi minimal 6 karakter.". | MINI PROJECT butir 3 | Sesudah |
| 13 | after-home.png | Halaman home + FCM token terpotong sesudah refactor. | Login valid, tunggu izin notifikasi, screenshot kartu token (12 karakter + elipsis). | MINI PROJECT butir 3 | Sesudah |
| 14 | after-pengumuman.png | Halaman /pengumuman/3 sesudah refactor. | Klik notifikasi dengan data route /pengumuman/3, screenshot halaman. | MINI PROJECT butir 3 | Sesudah |
| 15 | after-grep-1.png | Pencarian sterilitas presentation: 0 temuan. | Jalankan perintah sterilitas presentation bagian E nomor 1, screenshot output kosong. | MINI PROJECT butir 2 | Sesudah |
| 16 | after-grep-2.png | Tiga pencarian Praktikum 1 pada presentation: 0 temuan. | Jalankan perintah 2a, 2b, 2c, screenshot semuanya kosong. | MINI PROJECT butir 2 | Sesudah |
| 17 | after-grep-3.png | Pencarian domain/core steril: 0 temuan. | Jalankan perintah sterilitas domain/core, screenshot output kosong. | MINI PROJECT butir 2 | Sesudah |
| 18 | after-struktur.png | Pohon struktur lib/ dan test/ sesudah refactor. | PowerShell: `tree /F lib` dan `tree /F test`, atau Explorer VS Code. | MINI PROJECT butir 1 dan 6 | Sesudah |
| 19 | after-test.png | Output flutter analyze bersih & flutter test sesudah refactor: 37 test lulus. | Jalankan `flutter analyze` dan `flutter test`, screenshot bagian akhir "All tests passed!". | HASIL TEST | Sesudah |
| 20 | ai-prompt.png | Prompt AI Challenge dan ringkasan output awal. | Screenshot docs/ai-challenge.md bagian A dan B, atau prompt di panel AI. | AI PROMPT CHALLENGE | Dokumentasi |

B. UJI MANUAL 5 MENIT: FITUR AUTH

Persiapan: `cd campus_notify`, `flutter pub get`, `flutter run` di perangkat/emulator. Jangan gunakan akun atau token asli di screenshot.

1. Guard saat belum login (1 menit)
   - Hapus data aplikasi atau logout lebih dulu.
   - Buka aplikasi; pastikan diarahkan ke /login, bukan home.
   - Coba buka deep link /pengumuman/3 saat belum login; harus tetap di /login.
   - Bukti yang diharapkan: halaman login tampil; tidak ada error merah.

2. Login tidak valid (2 menit)
   - Email tanpa @, kata sandi 6 karakter atau lebih; tekan Masuk.
   - Harapan: pesan "Email tidak valid. Sertakan tanda @." (Failure, bukan exception).
   - Email valid, kata sandi 5 karakter; tekan Masuk.
   - Harapan: pesan "Kata sandi minimal 6 karakter.".
   - Pastikan tidak ada teks "Exception:" di layar.

3. Login valid dan logout (2 menit)
   - Email mengandung @ dan kata sandi minimal 6 karakter; tekan Masuk.
   - Harapan: pindah ke home, kartu "FCM token (terpotong)" tampil.
   - Tekan ikon logout; harapan: kembali ke /login dan token akses terhapus (buka aplikasi lagi tetap di login).

C. UJI MANUAL 5 MENIT: FITUR ANNOUNCEMENTS / PUSH

Persiapan: izin notifikasi diberikan; Firebase Console atau backend uji siap mengirim pesan dengan data `route: /pengumuman/3`. Jangan tampilkan token penuh di screenshot.

1. Izin dan token (1 menit)
   - Login valid; saat diminta izin, pilih Izinkan.
   - Harapan: kartu token menampilkan 12 karakter pertama + "…", bukan token penuh.
   - Tolak izin pada percobaan lain; harapan: aplikasi tidak crash, tidak ada POST /devices, dan topik tidak disubscribe (cek log; tidak perlu screenshot token).

2. Deduplikasi token (1 menit)
   - Tutup dan buka aplikasi tanpa menghapus data; login bila perlu.
   - Harapan: token yang sama tidak dikirim ulang ke POST /devices (lihat log "[FCM] token dikirim..." hanya sekali untuk token yang sama).

3. Notifikasi foreground (1 menit)
   - Saat aplikasi terbuka, kirim pesan FCM dengan notification dan data route /pengumuman/3.
   - Harapan: local notification muncul (bukan banner bawaan), ketuk notifikasi, aplikasi membuka /pengumuman/3.

4. Notifikasi background (1 menit)
   - Tekan Home agar aplikasi di background, kirim pesan yang sama, ketuk notifikasi.
   - Harapan: aplikasi dibuka ke /pengumuman/3 setelah status login siap; guard tidak memotong deep link.

5. Notifikasi terminated (1 menit)
   - Force stop aplikasi, kirim pesan, ketuk notifikasi.
   - Harapan: aplikasi start, menunggu authStateProvider.future, lalu membuka /pengumuman/3. Bila belum login, guard boleh mengarahkan ke /login; setelah login, deep link yang tersimpan diproses.

D. BUKTI YANG HARUS DIPENUHI

- Screenshot before/after diambil dari build yang berbeda (sebelum dan sesudah refactor) dengan akun dan langkah yang sama.
- Tiga pencarian sterilitas sesudah refactor menunjukkan 0 temuan.
- flutter analyze bersih dan flutter test lulus; screenshot after-test.png.
- Tidak ada klaim "perilaku identik" tanpa hasil uji manual di perangkat. Bagian ini yang membuktikannya.
