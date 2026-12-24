TUJUAN

Melakukan security review, threat modeling berbasis OWASP Mobile Top 10 (2024), hardening kode serta konfigurasi Android, pengujian negatif dan regresi keamanan, dan penyusunan risk register pada aplikasi Flutter Secure Campus (secure_campus_app).

RUANG LINGKUP DAN FITUR KEAMANAN

- Penyimpanan kredensial aman menggunakan flutter_secure_storage 11.2.0 (Android Keystore + AES_GCM_NoPadding + RSA_ECB_OAEPwithSHA_256andMGF1Padding) di balik abstraksi TokenStore dan SessionManager
- Siklus hidup token lengkap meliputi login, tampilan token tersamar (LogRedactor.maskTokenPreview), rotasi refresh token, penghapusan token lokal otomatis saat 401/revoke, dan logout
- Pemisahan konfigurasi publik non-rahasia melalui String.fromEnvironment('API_BASE_URL') dan template .env.example serta proteksi .gitignore terhadap .env, *.jks, *.keystore, *.p12, key.properties, build/symbols/, *.apk, dan *.aab
- Keamanan komunikasi API dengan penolakan cleartext HTTP (usesCleartextTraffic=false, enforceHttpsUri), network_security_config.xml hanya mempercayai system CA, serta certificate pinning Dio (SecurityContext withTrustedRoots: false dan badCertificateCallback mengembalikan false) memakai aset PEM assets/certs/api_ca.pem
- Perlindungan layar sensitif menggunakan FLAG_SECURE melalui MethodChannel di MainActivity.kt serta penonaktifan backup Android (android:allowBackup=false)
- Redaksi log otomatis (LogRedactor.redact) untuk JWT, Bearer token, email, password, api_key, dan query string URL dengan logging dibatasi hanya pada kDebugMode
- Build release terhardening dengan R8 (isMinifyEnabled=true, isShrinkResources=true) serta Dart obfuscation dan pemisahan simbol debug (--obfuscate --split-debug-info=build/symbols)

STACK TEKNOLOGI

- Flutter 3.47.2
- Dart 3.13.2
- flutter_secure_storage 11.2.0
- dio 5.11.1
- shared_preferences 2.5.6 (hanya untuk preferensi non-sensitif)
- Android Keystore, Network Security Config, FLAG_SECURE, dan R8/ProGuard

DOKUMEN AUDIT KEAMANAN

- Threat modeling dan pemetaan OWASP Mobile Top 10 (2024): [docs/threat-model.md](docs/threat-model.md)
- Temuan security review, perbaikan hardening, AI Prompt Challenge, Verification Checklist, Refactoring Challenge, dan Mini Project Industry Challenge: [docs/security-review.md](docs/security-review.md)
- Risk register risiko sisa, keputusan penerimaan risiko, dan audit rantai pasok dependensi: [docs/risk-register.md](docs/risk-register.md)

STRUKTUR PROYEK

```text
15-week-15-secure-mobile-development/
  docs/
    threat-model.md
    security-review.md
    risk-register.md
  screenshots/
    w15-analyze-test.png
    w15-obfuscated-build.png
    w15-storage-audit.png
    w15-app-security-home.png
    w15-app-session-pinning.png
  secure_campus_app/
    android/
      app/
        src/main/
          AndroidManifest.xml
          kotlin/com/example/secure_campus_app/MainActivity.kt
          res/xml/network_security_config.xml
        build.gradle.kts
        proguard-rules.pro
      key.properties.example
    assets/certs/api_ca.pem
    lib/
      config/app_config.dart
      presentation/security_home_page.dart
      security/
        log_redactor.dart
        pinned_dio_client.dart
        screen_security.dart
        session_manager.dart
        token_store.dart
      main.dart
    test/
      log_redactor_test.dart
      pinned_dio_test.dart
      token_store_test.dart
      widget_test.dart
    .env.example
    .gitignore
    pubspec.yaml
  README.md
```

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 15-week-15-secure-mobile-development/secure_campus_app)
2. Unduh dependensi package (flutter pub get)
3. Verifikasi format, analisis statis, dan seluruh pengujian keamanan (dart format --output=none --set-exit-if-changed ., flutter analyze --fatal-infos, flutter test)
4. Audit rantai pasok dependensi (flutter pub deps --style=compact dan flutter pub outdated)
5. Bangun artefak release obfuscated (flutter build apk --release --obfuscate --split-debug-info=build/symbols dan flutter build appbundle --release --obfuscate --split-debug-info=build/symbols)
6. Instal dan uji pada perangkat Android fisik (adb -s OBINPVAUP7E6TCVW install -r build/app/outputs/flutter-apk/app-release.apk)

HASIL PRAKTIKUM DAN VERIFIKASI KEAMANAN

1. Pemeriksaan format, analisis statis ketat, dan 9 pengujian otomatis (unit test positif/negatif serta widget test) lulus seluruhnya tanpa error maupun info lint:

- dart format --output=none --set-exit-if-changed .: Formatted 12 files (0 changed)
- flutter analyze --fatal-infos: No issues found!
- flutter test: 9 / 9 lulus (2 test LogRedactor, 2 test HTTPS & Dio pinning, 4 test TokenStore/SessionManager termasuk uji negatif 401 dan logout, serta 1 widget test SecureCampusApp)

![Hasil dart format, flutter analyze --fatal-infos, dan 9 pengujian keamanan](screenshots/w15-analyze-test.png)

2. Build release obfuscated dengan pemisahan simbol debug dan R8 berhasil penuh:

- build/app/outputs/flutter-apk/app-release.apk: 44.38 MB (46.540.931 byte)
- build/app/outputs/bundle/release/app-release.aab: 44.33 MB (46.479.249 byte)
- Simbol debug tersimpan terpisah di build/symbols/ (app.android-arm.symbols, app.android-arm64.symbols, app.android-x64.symbols) dan dikecualikan dari Git melalui .gitignore.

![Hasil build obfuscated APK, AAB, dan file simbol debug](screenshots/w15-obfuscated-build.png)

3. Demo perbandingan penyimpanan nyata pada perangkat fisik Android OBINPVAUP7E6TCVW menggunakan adb shell run-as:

- Pada build debug, file FlutterSharedPreferences.xml hanya berisi preferensi non-sensitif (onboarding_seen=true, theme_preference=light), sedangkan access_token dan refresh_token di FlutterSecureStorage.xml tersimpan sebagai ciphertext terenkripsi (AES_GCM_NoPadding + RSA_ECB_OAEPwithSHA_256andMGF1Padding) tanpa satu pun teks token asli.
- Pada build obfuscated release, perintah adb shell run-as ditolak langsung oleh OS dengan pesan run-as: package not debuggable: com.example.secure_campus_app yang membuktikan android:debuggable tidak aktif.

![Hasil audit penyimpanan adb shell run-as pada build debug dibanding obfuscated release](screenshots/w15-storage-audit.png)

4. Pengujian langsung aplikasi obfuscated release pada perangkat fisik Android OBINPVAUP7E6TCVW membuktikan tampilan hardening aktif, login menyimpan token ke Android Keystore dengan pratinjau tersamar (acc_***9f2a), dan pengujian certificate pinning terhadap host dengan sertifikat asing ditolak secara aman (DITOLAK (Aman)). Kontrol FLAG_SECURE juga tersedia pada sakelar perlindungan layar sensitif di bagian bawah kartu.

![Tampilan awal aplikasi obfuscated release Secure Campus di perangkat Android](screenshots/w15-app-security-home.png)

![Tampilan sesi aktif tersamar dan penolakan sertifikat asing oleh Dio certificate pinning](screenshots/w15-app-session-pinning.png)

REFLEKSI

Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?

  Risiko dengan dampak paling besar adalah kebocoran kredensial sesi (M1 dan M9) serta penyadapan komunikasi jaringan tanpa perlindungan TLS yang ketat (M5). Jika access token atau refresh token bocor dari SharedPreferences, log debug, atau jaringan Wi-Fi publik, penyerang dapat mengambil alih akun pengguna tanpa perlu mengetahui password asli. Dampaknya mencakup akses tidak sah terhadap data pribadi mahasiswa dan hilangnya kepercayaan terhadap sistem kampus.

Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?

  Pada kondisi awal proyek Flutter bawaan, belum ada pemisahan penyimpanan aman untuk token, AndroidManifest belum menonaktifkan allowBackup maupun cleartext traffic, belum ada network_security_config maupun certificate pinning, log belum disamarkan, dan build release belum memakai obfuscation serta R8. Prioritas perbaikan disusun berdasarkan kombinasi dampak dan kemungkinan tertinggi terlebih dahulu, yaitu memindahkan token ke FlutterSecureStorage dengan pembersihan otomatis saat 401/logout, menutup cleartext dan menambahkan certificate pinning, menerapkan redaksi log, lalu menyelesaikan hardening manifest, FLAG_SECURE, dan build obfuscated.

Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?

  Ada dua rekomendasi AI yang ditolak setelah diverifikasi langsung terhadap kode dan versi paket. Pertama, AI menandai nilai default API_BASE_URL staging pada String.fromEnvironment sebagai hardcoded secret padahal URL staging merupakan konfigurasi publik non-rahasia. Kedua, AI merekomendasikan parameter AndroidOptions(encryptedSharedPreferences: true) pada FlutterSecureStorage, tetapi pada flutter_secure_storage 11.2.0 parameter tersebut sudah dihapus karena Jetpack Security EncryptedSharedPreferences telah usang dan diganti enkripsi AES-GCM langsung berbasis Android Keystore melalui AndroidOptions().

Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?

  Risiko sisa yang diterima secara terdokumentasi di docs/risk-register.md meliputi keterbatasan pencegahan analisis memori runtime pada perangkat yang sengaja di-root oleh pemiliknya sendiri, status USB Debugging pada perangkat uji pengembang, serta pembaruan mayor dependensi transitif yang masih terkunci constraint SDK Flutter. Risiko perangkat root diterima di sisi klien karena pemblokiran penuh rentan false positive pada perangkat mahasiswa, sedangkan perlindungan inti tetap ditegakkan di backend melalui otorisasi ketat dan access token berumur pendek.
