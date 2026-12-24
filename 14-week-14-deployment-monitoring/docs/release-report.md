LAPORAN RILIS BETA KANDIDAT v1.1.0+21

IDENTITAS KANDIDAT RILIS

- Aplikasi: Campus Notify Beta (com.example.campus_notify)
- Versi dan build number: 1.1.0+21 (versionName 1.1.0, versionCode 21)
- Tanggal uji: 24 Desember 2026
- Basis proyek Firebase: week-6-82079 (Android App ID: 1:324841675046:android:68fe6dfeaaae0e852949e7)
- Artefak lokal terverifikasi:
  - build/app/outputs/flutter-apk/app-release.apk (45.35 MB, 47.557.331 byte, R8 minify dan shrinkResources aktif)
  - build/app/outputs/bundle/release/app-release.aab (46.29 MB, 48.533.648 byte, siap untuk track pengujian internal)
- Mapping file R8 Crashlytics: 862f888db7b547ca944172d98bb1bfd0

BUKTI DISTRIBUSI DAN KETERBATASAN LAYANAN

- Metode distribusi yang dijalankan: instalasi langsung kandidat APK release (app-release.apk) ke perangkat uji fisik Android M2006C3LI (Device ID OBINPVAUP7E6TCVW) melalui adb install -r sebagai demonstrasi pengujian beta privat.
- Keterbatasan akses layanan eksternal:
  - Akun Google Play Console tidak tersedia untuk mengunggah app-release.aab ke track Internal testing secara langsung.
  - Firebase CLI belum terpasang dan sesi login Firebase Console tidak dilakukan dari lingkungan otomatisasi sehingga tampilan web dashboard Crashlytics dan Analytics tidak diambil secara palsu.
  - Sebagai pengganti yang terverifikasi secara nyata, build app-release.aab tetap dihasilkan penuh, aplikasi release diinstal di perangkat fisik, dan pengiriman telemetry Firebase Crashlytics serta Analytics diverifikasi langsung lewat log native Android (adb logcat tag FA, FA-SVC, dan FirebaseCrashlytics).

HASIL PEMERIKSAAN DAN UJI PERANGKAT

1. Pemeriksaan Pra-Build

- dart format --output=none --set-exit-if-changed .: Formatted 7 files (0 changed)
- flutter analyze --fatal-infos: No issues found!
- flutter test: 6 dari 6 lulus (2 unit test LogSanitizer, 2 unit test InMemoryTelemetryService, 2 widget test CampusNotifyBetaApp)
- flutter build apk --release: sukses dalam 68.8s (45.35 MB)
- flutter build appbundle --release: sukses dalam 28.6s (46.29 MB)

2. Pengujian Build Release di Perangkat Fisik

- Perangkat: Xiaomi M2006C3LI (Android fisik, ID OBINPVAUP7E6TCVW)
- Hasil startup: aplikasi terbuka normal dalam mode Release (chip Release v1.1.0+21, status Firebase week-6-82079 Aktif) tanpa crash.
- Verifikasi Firebase Analytics: tombol Kirim Event beta_feedback_sent dengan kategori Performa mencatat event native pada FA-SVC:
  - origin=app, name=beta_feedback_sent, params={screen_name=home, category=performa}
  - Tidak ada email, token, nomor induk, atau teks bebas pengguna yang ikut terkirim.
- Verifikasi Firebase Crashlytics:
  - SDK Firebase Crashlytics 21.1.1 terinisialisasi dengan status server activated dan collect_logged_exceptions=true.
  - Tombol Kirim Error Non-Fatal Crashlytics berhasil menyimpan laporan non-fatal ke disk persistence (FirebaseCrashlytics: disk worker: log non-fatal event to persistence).

TEMUAN, DAMPAK, DAN KEPUTUSAN RILIS

| No | Temuan | Dampak | Status |
| --- | --- | --- | --- |
| 1 | R8 gagal pada percobaan build release pertama karena referensi opsional com.google.android.play.core.* pada deferred components Flutter | Tinggi (memblokir build APK dan AAB release) | Selesai diperbaiki dengan aturan -dontwarn com.google.android.play.core.** di android/app/proguard-rules.pro |
| 2 | Signing release lokal masih fallback ke debug keystore ketika android/key.properties belum dibuat | Tinggi untuk publikasi Play Store (belum boleh rilis publik) | Terkendali untuk uji internal, wajib memakai upload keystore produksi sebelum unggah Play Console |
| 3 | Judul AppBar Campus Notify Beta sedikit terpotong (Campus Notify...) pada layar lebar 720 px ketika chip Release v1.1.0+21 ditampilkan di kanan | Rendah (kosmetik UI, tidak menghambat fungsi) | Dicatat untuk perbaikan pada build berikutnya (1.1.1+22) |

Keputusan Rilis: LANJUT TERBATAS KE INTERNAL TESTING (BELUM KE PRODUKSI)

- Alasan: seluruh pemeriksaan format, analisis statis, unit/widget test, build APK/AAB dengan R8, startup release di perangkat fisik, serta telemetry Analytics dan Crashlytics berjalan lancar tanpa crash.
- Syarat sebelum memperluas ke Closed/Open Beta atau Produksi: menyiapkan upload keystore produksi lewat android/key.properties (di luar Git), mengunggah AAB ke Google Play Console Internal Testing atau Firebase App Distribution, memverifikasi tampilan event di dashboard Firebase Console setelah delay pemrosesan, dan merapikan judul AppBar di versi 1.1.1+22.

PENGGUNAAN AI UNTUK ANALISIS LOG DAN VERIFIKASI

1. Contoh Log Mentah Sebelum Disamarkan (TIDAK dikirim ke AI)

```text
2026-12-24 17:05:11 E/SyncWorker: Gagal memuat profil user=mahasiswa@polinema.ac.id Bearer eyJhbGciOiJIUzI1NiJ9 api_key=AIzaSySampleKey999 https://api.kampus.id/v1/profile?token=abc&nim=244107020103
ERROR: R8: Missing class com.google.android.play.core.splitcompat.SplitCompatApplication
```

2. Konteks Log Setelah Disamarkan oleh LogSanitizer (Aman dikirim ke AI)

```text
2026-12-24 17:05:11 E/SyncWorker: Gagal memuat profil user=[REDACTED_EMAIL] Bearer [REDACTED_TOKEN] api_key=[REDACTED_SECRET] https://api.kampus.id/v1/profile?[REDACTED_QUERY]
ERROR: R8: Missing class com.google.android.play.core.splitcompat.SplitCompatApplication
```

3. Ringkasan Hipotesis AI dan Verifikasi Teknis

- Hipotesis AI: error R8 berasal dari kelas opsional Play Core untuk deferred components Flutter yang tidak dipakai aplikasi, sehingga cukup menambahkan -dontwarn com.google.android.play.core.** pada proguard-rules.pro sambil mempertahankan -keepattributes SourceFile,LineNumberTable untuk stack trace Crashlytics.
- Verifikasi yang dilakukan:
  - Memeriksa file android/app/proguard-rules.pro dan build.gradle.kts.
  - Menjalankan ulang flutter build apk --release dan flutter build appbundle --release hingga exit code 0.
  - Memasang app-release.apk pada perangkat fisik OBINPVAUP7E6TCVW dan memastikan aplikasi berjalan normal tanpa ClassNotFoundException serta Crashlytics memuat Mapping file ID 862f888db7b547ca944172d98bb1bfd0.
