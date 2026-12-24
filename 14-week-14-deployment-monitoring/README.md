TUJUAN

Menyiapkan kandidat rilis beta Android (APK dan AAB) untuk aplikasi Campus Notify Beta (campus_notify_beta v1.1.0+21) dengan konfigurasi R8/ProGuard, dukungan release signing kondisional yang aman, integrasi Firebase Crashlytics dan Firebase Analytics non-sensitif, sanitasi log untuk perlindungan data pribadi, pengujian langsung build release di perangkat fisik Android, serta penyusunan laporan keputusan rilis di docs/release-report.md.

FITUR UTAMA

- Konfigurasi rilis Android pada android/app/build.gradle.kts dengan versionName 1.1.0 dan versionCode 21 (pubspec.yaml: 1.1.0+21), R8 code shrinking (isMinifyEnabled = true, isShrinkResources = true), serta aturan ProGuard di android/app/proguard-rules.pro
- Dukungan signing rilis aman yang membaca android/key.properties secara kondisional dengan template android/key.properties.example dan proteksi .gitignore terhadap *.jks, *.keystore, key.properties, .env, *.apk, dan *.aab
- Integrasi Firebase Core, Firebase Crashlytics (FlutterError.onError dan PlatformDispatcher.instance.onError + plugin Gradle Crashlytics), dan Firebase Analytics terhubung ke project week-6-82079 (com.example.campus_notify)
- Modul LogSanitizer (lib/core/log_sanitizer.dart) yang menyamarkan email, token Bearer, api_key, user ID, dan query URL privat sebelum dikirim ke Crashlytics, Analytics, maupun analisis AI
- Halaman Campus Notify Beta (lib/presentation/beta_home_page.dart) untuk memverifikasi status build release, checklist internal, pengiriman event non-sensitif beta_feedback_sent, dan pengujian laporan error non-fatal Crashlytics
- Laporan rilis dan evaluasi telemetry lengkap di docs/release-report.md

STACK TEKNOLOGI

- Flutter 3.47.2
- Dart 3.13.2
- firebase_core 5.3.0
- firebase_crashlytics 6.2.0 (Gradle plugin 3.0.3)
- firebase_analytics 13.2.0
- Google Services Gradle plugin 4.5.0
- Android R8 dan ProGuard

STRUKTUR PROYEK

```text
14-week-14-deployment-monitoring/
  campus_notify_beta/
    android/
      app/
        build.gradle.kts
        google-services.json
        proguard-rules.pro
      key.properties.example
      settings.gradle.kts
    lib/
      core/
        log_sanitizer.dart
        telemetry_service.dart
      presentation/
        beta_home_page.dart
      main.dart
    test/
      log_sanitizer_test.dart
      telemetry_service_test.dart
      widget_test.dart
    .gitignore
    pubspec.yaml
  docs/
    release-report.md
  screenshots/
    w14-analyze-test.png
    w14-release-build.png
    w14-app-beta-home.png
    w14-app-telemetry-sent.png
    w14-logcat-telemetry.png
  README.md
```

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 14-week-14-deployment-monitoring/campus_notify_beta)
2. Unduh dependensi package (flutter pub get)
3. Verifikasi format, analisis statis, dan pengujian (dart format --output=none --set-exit-if-changed ., flutter analyze --fatal-infos, flutter test)
4. Jika menggunakan upload keystore produksi lokal, salin android/key.properties.example menjadi android/key.properties lalu isi kredensial keystore tanpa meng-commit file tersebut ke Git
5. Bangun artefak release (flutter build apk --release dan flutter build appbundle --release)
6. Instal APK release ke perangkat uji Android (adb -s OBINPVAUP7E6TCVW install -r build/app/outputs/flutter-apk/app-release.apk) dan jalankan pengujian telemetry

HASIL PRAKTIKUM DAN TUGAS

1. Hasil verifikasi kualitas kode dan pengujian otomatis lulus tanpa error maupun info lint:

- dart format --output=none --set-exit-if-changed .: Formatted 7 files (0 changed)
- flutter analyze --fatal-infos: No issues found!
- flutter test: 6 / 6 lulus (2 unit test LogSanitizer, 2 unit test InMemoryTelemetryService, 2 widget test CampusNotifyBetaApp)

![Hasil dart format, flutter analyze, dan 6 unit serta widget test](screenshots/w14-analyze-test.png)

2. Hasil build kandidat rilis Android v1.1.0+21 dengan R8 aktif:

- build/app/outputs/flutter-apk/app-release.apk: 45.35 MB (47.557.331 byte), selesai dalam 68.8s
- build/app/outputs/bundle/release/app-release.aab: 46.29 MB (48.533.648 byte), selesai dalam 28.6s
- Catatan keamanan: folder build/ beserta file .apk dan .aab tidak di-commit ke Git (terdaftar di .gitignore).

![Hasil build flutter build apk --release dan flutter build appbundle --release](screenshots/w14-release-build.png)

3. Hasil pengujian instalasi build release (app-release.apk) pada perangkat fisik Android M2006C3LI (ID OBINPVAUP7E6TCVW) menunjukkan mode Release v1.1.0+21 aktif, Firebase project week-6-82079 aktif, pengiriman event Analytics beta_feedback_sent (screen_name=home, category=performa), serta pencatatan error non-fatal Crashlytics tersanitasi.

![Tampilan awal aplikasi release Campus Notify Beta v1.1.0+21 di perangkat Android](screenshots/w14-app-beta-home.png)

![Tampilan setelah mengirim event Analytics dan error non-fatal Crashlytics di perangkat Android](screenshots/w14-app-telemetry-sent.png)

4. Verifikasi telemetry native melalui adb logcat (tag FA, FA-SVC, dan FirebaseCrashlytics) membuktikan Firebase Crashlytics 21.1.1 terinisialisasi dengan R8 Mapping file ID 862f888db7b547ca944172d98bb1bfd0, server Crashlytics berstatus activated, event beta_feedback_sent tercatat tanpa PII, dan error non-fatal tersimpan di disk persistence Crashlytics.

![Output adb logcat verifikasi inisialisasi Firebase Crashlytics dan event Analytics beta_feedback_sent](screenshots/w14-logcat-telemetry.png)

5. Dokumen laporan rilis, bukti distribusi alternatif beserta keterbatasan akses Play Console dan Firebase Console, tabel triage temuan, keputusan rilis, serta dokumentasi penggunaan AI pada log tersanitasi tersedia lengkap di [docs/release-report.md](docs/release-report.md).

REFLEKSI

Bukti apa yang diperlukan sebelum memperluas distribusi beta?

  Sebelum memperluas distribusi beta ke kelompok pengguna yang lebih besar, diperlukan bukti bahwa commit kandidat telah lulus seluruh pemeriksaan otomatis (format, analisis statis, dan test), build release APK maupun AAB berhasil dibangun dengan R8 dan konfigurasi signing yang tepat, instalasi serta alur utama sudah diuji langsung di perangkat fisik nyata, tidak ada crash baru pada sesi awal di Crashlytics, dan event Analytics non-sensitif tercatat pada versi serta build number yang sesuai.

Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?

  Keputusan menahan atau melanjutkan rilis diambil berdasarkan gabungan sinyal telemetry dan reproduksi bug nyata. Jika ditemukan crash yang mengenai alur utama, kegagalan build atau signing, atau penurunan crash-free users yang signifikan, rilis harus ditahan dan dicatat akar masalah, dampak, serta versi perbaikannya. Sebaliknya, jika seluruh alur inti berjalan lancar, tidak ada temuan kritis terbuka, dan temuan yang tersisa hanya bersifat kosmetik minor, rilis dapat dilanjutkan secara bertahap sambil menjadwalkan perbaikan minor di versi berikutnya.

Data apa yang tidak perlu dikirim ke layanan monitoring?

  Data pribadi dan kredensial tidak boleh dikirim ke Firebase Analytics, Crashlytics, maupun alat analisis AI. Contohnya adalah alamat email, nomor telepon, NIM atau ID pengguna asli, password, token autentikasi seperti Bearer JWT, API key privat, isi formulir sensitif pengguna, serta URL yang memuat parameter query rahasia. Layanan monitoring cukup menerima nama event yang terstruktur, nama layar, kategori aksi, versi aplikasi, dan stack trace yang sudah disamarkan.
