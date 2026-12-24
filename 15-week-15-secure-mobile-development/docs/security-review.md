SECURITY REVIEW, HARDENING, DAN AI CHALLENGE

1. TEMUAN SECURITY REVIEW DAN PERBAIKAN (HARDENING)

| Field | SEC-001 | SEC-002 | SEC-003 | SEC-004 | SEC-005 |
| --- | --- | --- | --- | --- | --- |
| Temuan | Token sesi berisiko disimpan di penyimpanan biasa yang terbaca plaintext pada build debug atau backup | Komunikasi jaringan default tidak menolak cleartext HTTP dan belum memverifikasi sertifikat terpin | Konfigurasi manifest default mengizinkan backup aplikasi (allowBackup tidak dinonaktifkan) dan layar sensitif dapat di-screenshot | Pesan log berpotensi mencetak token, email, atau query URL sensitif | Build release default belum mengaktifkan Dart obfuscation, pemisahan debug symbols, dan R8 shrinking |
| Bukti Sebelum | Nilai di FlutterSharedPreferences.xml terbaca langsung dalam plaintext via adb shell run-as | AndroidManifest.xml default tidak memiliki usesCleartextTraffic=false maupun networkSecurityConfig | AndroidManifest.xml default tanpa allowBackup=false dan MainActivity.kt tanpa kontrol FLAG_SECURE | Logging mentah tanpa penyamaran dapat mencatat header Bearer dan email pengguna | build.gradle.kts default tanpa isMinifyEnabled=true dan build tanpa --obfuscate |
| Dampak | Pencurian sesi pengguna melalui perangkat root atau ekstraksi backup | Penyadapan sesi dan serangan MITM di jaringan publik | Kebocoran data lokal melalui backup dan tangkapan layar tidak sah | Kebocoran kredensial dan data pribadi (pelanggaran prinsip UU PDP) | Memudahkan analisis balik kode aplikasi dari artefak rilis |
| Kemungkinan | Sedang | Sedang | Sedang | Tinggi | Sedang |
| Severity | Tinggi | Tinggi | Sedang | Tinggi | Sedang |
| Mitigasi | Memindahkan seluruh token ke SecureTokenStore berbasis FlutterSecureStorage (Android Keystore) serta uji negatif 401 dan logout | Menambahkan usesCleartextTraffic=false, network_security_config.xml (hanya system CA), enforceHttpsUri, dan buildPinnedDio dengan badCertificateCallback=false | Menambahkan android:allowBackup=false dan MethodChannel setFlagSecure di MainActivity.kt | Membuat LogRedactor.redact, maskTokenPreview, dan membatasi safeLogEvent hanya pada kDebugMode | Mengaktifkan R8 minify + shrinkResources di build.gradle.kts serta membangun dengan --obfuscate --split-debug-info=build/symbols |
| Status | Diperbaiki dan terverifikasi | Diperbaiki dan terverifikasi | Diperbaiki dan terverifikasi | Diperbaiki dan terverifikasi | Diperbaiki dan terverifikasi |

2. AI PROMPT CHALLENGE DAN VERIFIKASI MANUAL

Prompt yang Digunakan (Konteks Disamarkan)

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, autentikasi JWT, Dio, penyimpanan lokal.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan, berikan: kategori, alasan, dampak, bukti yang perlu diperiksa,
dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (sudah disamarkan):
- TokenStore menyimpan access_token dan refresh_token ke FlutterSecureStorage
- Dio menggunakan SecurityContext(withTrustedRoots: false) dengan aset PEM CA
- AndroidManifest mengatur allowBackup=false, usesCleartextTraffic=false
```

AI Verification Checklist

1. Apakah temuan merujuk kode yang benar-benar ada pada versi saat ini?
   Ya, seluruh temuan yang diterima diverifikasi langsung terhadap file lib/security/token_store.dart, lib/security/pinned_dio_client.dart, lib/security/log_redactor.dart, dan android/app/src/main/AndroidManifest.xml.
2. Apakah ada false positive akibat konteks yang tidak lengkap?
   Ya, AI menandai variabel defaultValue: 'https://staging.example.ac.id' pada String.fromEnvironment sebagai potensi hardcoded secret (M1). Setelah diperiksa, URL staging adalah konfigurasi publik non-rahasia, bukan credential.
3. Apakah ada false negative yang tidak disebutkan AI?
   Ya, AI tidak menyebutkan risiko R8 memutus build release pada referensi opsional com.google.android.play.core.* serta kebutuhan memblokir build/symbols/ di .gitignore agar simbol debug tidak terunggah ke Git.
4. Apakah rekomendasi masih berlaku untuk versi paket yang digunakan?
   Tidak seluruhnya. AI menyarankan AndroidOptions(encryptedSharedPreferences: true) pada FlutterSecureStorage, tetapi pada flutter_secure_storage 11.2.0 opsi encryptedSharedPreferences sudah dihapus karena Jetpack Security EncryptedSharedPreferences deprecated dan diganti penyimpanan AES-GCM langsung berbasis Android Keystore melalui AndroidOptions(). Rekomendasi lama tersebut ditolak dan disesuaikan dengan API versi 11.2.0.
5. Apakah perbaikan berpotensi menimbulkan risiko baru?
   Ya, certificate pinning tanpa rencana rotasi dan backup pin dapat memutus akses pengguna saat sertifikat server kedaluwarsa. Mitigasi operasional dicatat di docs/risk-register.md.
6. Apakah tersedia test, bukti reproduksi, atau dokumentasi resmi yang mendukung?
   Ya, seluruh perbaikan diverifikasi lewat 9 unit dan widget test (termasuk uji negatif 401, cleartext HTTP, dan redaksi JWT/email), uji live penolakan sertifikat asing di perangkat fisik, demo adb shell run-as pada build debug vs release, serta build obfuscated APK dan AAB.

3. REFACTORING CHALLENGE

- Temuan prioritas tinggi yang dipilih: SEC-001 (isolasi penyimpanan token dan pembersihan sesi 401) serta SEC-004 (redaksi log sensitif).
- Refactoring yang dilakukan: memisahkan kontrak abstract interface class TokenStore dari implementasi SecureTokenStore (lib/security/token_store.dart), menambahkan SessionManager (lib/security/session_manager.dart) dengan pembersihan token otomatis saat 401/revoke dan tampilan token tersamar lewat LogRedactor.maskTokenPreview.
- Verifikasi: 4 unit test di test/token_store_test.dart, 2 unit test di test/log_redactor_test.dart, 1 widget test end-to-end UI di test/widget_test.dart, serta pengujian langsung pada perangkat OBINPVAUP7E6TCVW.

4. MINI PROJECT / INDUSTRY CHALLENGE (SKENARIO APLIKASI KAMPUS)

Skenario: Aplikasi Portal dan Notifikasi Kampus (Secure Campus) yang digunakan mahasiswa untuk melihat pengumuman internal, status akademik, dan sesi login berbasis JWT.

1. Tiga Aset Paling Kritis dan Ancamannya
   - Access token dan refresh token mahasiswa: ancaman pengambilalihan akun melalui pencurian penyimpanan lokal (M9) atau penyadapan jaringan Wi-Fi kampus (M5).
   - Data pribadi mahasiswa (NIM, email institusi, riwayat akademik): ancaman kebocoran data lewat log debug, screenshot, backup tidak terenkripsi, atau IDOR API (M3, M6).
   - Signing key rilis dan pipeline distribusi APK/AAB: ancaman distribusi aplikasi termodifikasi bila keystore bocor atau dependensi disusupi (M2, M7).

2. Dua Kontrol Wajib Diterapkan
   - Penyimpanan token eksklusif di secure storage berbasis Android Keystore disertai penghapusan otomatis saat logout/401 dan penegakan otorisasi di backend.
   - Komunikasi HTTPS wajib dengan usesCleartextTraffic=false, network_security_config.xml tanpa user CA, dan certificate pinning dengan rencana rotasi untuk endpoint internal yang dikendalikan kampus.

3. Dua Risiko yang Secara Sadar Diterima (Terdokumentasi)
   - Pengguna pada perangkat yang sengaja di-root oleh pemiliknya sendiri tetap dapat menganalisis memori runtime saat aplikasi berjalan (tidak memblokir penuh seluruh perangkat root karena false positive tinggi pada ROM kustom mahasiswa, sedangkan mitigasi utama tetap di server lewat otorisasi dan token berumur pendek).
   - Pembaruan paket transitif tertentu yang terkunci constraint Flutter SDK (seperti code_assets dan hooks pada flutter pub outdated) diterima sementara hingga rilis Flutter stable berikutnya.

4. Rencana Verifikasi dalam Satu Sprint (2 Minggu)
   - Hari 1 sampai 3: threat modeling, audit AndroidManifest, network_security_config, dan pemindaian string rahasia di lib/.
   - Hari 4 sampai 7: implementasi secure storage, log redaction, certificate pinning dengan backup pin, dan FLAG_SECURE.
   - Hari 8 sampai 10: penulisan unit test negatif (401, cleartext, redaksi PII), widget test, dan uji langsung build debug vs obfuscated release di perangkat fisik.
   - Hari 11 sampai 14: evaluasi build release obfuscated, audit dependensi CI, finalisasi risk register, dan sign-off rilis.

5. Trade-off Keamanan, Kegunaan, dan Jadwal
   - Mengaktifkan FLAG_SECURE secara global pada semua layar akan menghambat pengguna mengambil screenshot pengumuman publik, sehingga FLAG_SECURE disediakan selektif untuk layar sensitif.
   - Certificate pinning meningkatkan proteksi MITM tetapi menambah beban operasional rotasi sertifikat sehingga hanya diterapkan pada domain API milik sendiri dengan masa berlaku dan backup pin terjadwal.
   - Fokus pada kontrol berdampak tinggi (secure storage, TLS/pinning, otorisasi server, obfuscation) memberi perlindungan terbesar dalam batas jadwal satu sprint tanpa menunda rilis.
