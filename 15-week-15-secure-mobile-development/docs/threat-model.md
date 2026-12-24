THREAT MODELING APLIKASI SECURE CAMPUS

1. PEMETAAN OWASP MOBILE TOP 10 (2024)

| Kode | Risiko | Relevansi pada Aplikasi | Kontrol yang Diterapkan |
| --- | --- | --- | --- |
| M1 | Improper Credential Usage | Access dan refresh token atau API key dapat bocor lewat kode sumber, SharedPreferences, atau log | Token disimpan di FlutterSecureStorage (Android Keystore), tidak ada credential hardcoded, LogRedactor menyamarkan token sebelum dicatat |
| M2 | Inadequate Supply Chain Security | Paket pihak ketiga usang atau sumber tidak jelas dapat membawa celah keamanan | Audit dependensi dengan flutter pub deps dan flutter pub outdated, mengunci versi pada pubspec.lock, memakai paket resmi terpelihara |
| M3 | Insecure Authentication/Authorization | Sesi tetap aktif setelah 401/revoke atau pengecekan akses hanya di klien | SessionManager menghapus token lokal saat 401/refresh gagal dan logout, validasi otorisasi tetap berada di server |
| M4 | Insufficient Input/Output Validation | Endpoint cleartext atau URL tidak valid dapat memicu kebocoran data | Fungsi enforceHttpsUri menolak skema non-HTTPS sebelum dipakai Dio, validasi input sisi server tetap diwajibkan |
| M5 | Insecure Communication | Penyadapan jaringan publik (MITM) lewat HTTP cleartext atau CA palsu | usesCleartextTraffic=false, network_security_config.xml hanya mempercayai system CA, Dio certificate pinning menolak sertifikat asing |
| M6 | Inadequate Privacy Controls | Kebocoran PII pada log debug, screenshot layar sensitif, atau penyimpanan berlebih | Data minimization (hanya preferensi non-sensitif di SharedPreferences), LogRedactor, logging debug hanya di kDebugMode, kontrol FLAG_SECURE |
| M7 | Insufficient Binary Protections | Build release tanpa obfuscation memudahkan reverse engineering | flutter build apk/appbundle --release --obfuscate --split-debug-info=build/symbols dan R8 isMinifyEnabled=true |
| M8 | Security Misconfiguration | Backup Android terbuka, debuggable di release, permission berlebih | allowBackup=false, usesCleartextTraffic=false, permission hanya INTERNET, release tidak debuggable |
| M9 | Insecure Data Storage | Token tersimpan plaintext di FlutterSharedPreferences.xml | Token dipindahkan penuh ke FlutterSecureStorage (AES-GCM + Android Keystore), dibuktikan lewat demo adb run-as |
| M10 | Insufficient Cryptography | Pembuatan algoritma kriptografi sendiri atau kunci statis di kode | Tidak menulis kriptografi sendiri, memakai Android Keystore lewat flutter_secure_storage dan TLS bawaan OS/Dart |

2. TABEL ASET DAN ANCAMAN (THREAT MODEL)

| No | Aset yang Dilindungi | Ancaman / Jalur Serangan | Kontrol yang Tersedia / Diterapkan | Likelihood | Impact | Risiko Awal |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Access Token dan Refresh Token | Pencurian sesi lewat akses fisik, perangkat root, atau backup ADB terhadap SharedPreferences | FlutterSecureStorage (Android Keystore), allowBackup=false, rotasi refresh token, auto-clear saat 401 dan logout | Sedang | Tinggi | Tinggi |
| 2 | Lalu Lintas API dan Payload Sesi | Man-in-the-middle (MITM) di Wi-Fi publik menggunakan HTTP atau proxy CA palsu | HTTPS wajib (enforceHttpsUri), usesCleartextTraffic=false, network_security_config.xml tanpa user CA, Dio certificate pinning dengan badCertificateCallback=false | Sedang | Tinggi | Tinggi |
| 3 | Konfigurasi Build dan Secrets | API key atau keystore ikut ter-commit ke riwayat Git atau diekstrak dari binary | .gitignore memblokir .env, *.jks, *.keystore, key.properties, build/symbols/, pemisahan konfigurasi publik via --dart-define | Sedang | Tinggi | Tinggi |
| 4 | Data Pribadi dan Informasi Layar Sensitif | Kebocoran lewat tangkapan layar, screen recording, log debug, atau clipboard | FLAG_SECURE lewat MethodChannel, LogRedactor untuk menyamarkan email/JWT/token/query, safeLogEvent hanya aktif di kDebugMode | Sedang | Sedang | Sedang |
| 5 | Artefak Binary Release (APK/AAB) | Reverse engineering simbol Dart dan kelas Java/Kotlin pada file rilis | Dart --obfuscate --split-debug-info=build/symbols serta Android R8 isMinifyEnabled=true dan isShrinkResources=true | Sedang | Sedang | Sedang |
| 6 | Rantai Pasok Dependensi | Kerentanan dari paket pihak ketiga yang tidak terpelihara atau versi rentan | Audit flutter pub outdated dan flutter pub deps --style=compact, penggunaan paket aktif (flutter_secure_storage 11.2.0, dio 5.11.1, shared_preferences 2.5.6) | Rendah | Tinggi | Sedang |
