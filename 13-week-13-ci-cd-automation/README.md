TUJUAN

Menyiapkan pipeline CI/CD otomatis menggunakan GitHub Actions untuk aplikasi Flutter CI/CD Task Board (cicd_task_app) agar pemeriksaan format kode, analisis statis, pengujian unit dan widget beserta cakupan kode, serta build artefak Android (APK dan AAB) berjalan konsisten pada setiap push maupun pull request.

FITUR UTAMA

- Proyek Flutter cicd_task_app dengan validasi judul tugas (isValidTaskTitle dan validateTaskTitle) serta utilitas semantic versioning (AppVersion) yang mem-parse dan menaikkan versi patch, minor, major, dan build number
- Konfigurasi environment publik lewat String.fromEnvironment('APP_ENV', defaultValue: 'staging') pada tampilan CI/CD Task Board
- Workflow GitHub Actions terisolasi untuk monorepo di .github/workflows/week13-ci.yml dengan filter paths khusus folder 13-week-13-ci-cd-automation/** dan working-directory mengarah ke cicd_task_app
- Pemeriksaan otomatis meliputi flutter pub get, dart format --output=none --set-exit-if-changed ., flutter analyze --fatal-infos, dan flutter test --coverage
- Build rilis otomatis flutter build apk --release dan flutter build appbundle --release yang diunggah bersama coverage/lcov.info sebagai artefak week13-android-builds (retensi 7 hari)
- Proteksi material sensitif melalui .gitignore (.env, *.jks, *.keystore, android/key.properties, service account JSON) serta template android/key.properties.example

STACK TEKNOLOGI

- Flutter 3.47.2 (stable)
- Dart 3.13.2
- GitHub Actions (ubuntu-latest)
- actions/checkout@v4
- actions/setup-java@v5 (Temurin Java 21)
- subosito/flutter-action@v2
- actions/upload-artifact@v4
- flutter_test dan flutter_lints

STRUKTUR PROYEK DAN WORKFLOW

```text
.github/
  workflows/
    week13-ci.yml
13-week-13-ci-cd-automation/
  ci/
    week13-ci.yml
  cicd_task_app/
    android/
      key.properties.example
    lib/
      domain/
        task_item.dart
        task_validator.dart
      presentation/
        ci_task_page.dart
      main.dart
    test/
      task_validator_test.dart
      widget_test.dart
    .gitignore
    pubspec.yaml
  screenshots/
    w13-local-ci-checks.png
    w13-github-actions-runs.png
    w13-github-actions-summary.png
  README.md
```

ARSITEKTUR PIPELINE CI/CD

Workflow .github/workflows/week13-ci.yml (salinan dokumentasi tersedia di ci/week13-ci.yml) dirancang dengan prinsip hak akses minimum (permissions: contents: read) dan concurrency cancel-in-progress agar run lama dibatalkan otomatis saat ada push baru di branch yang sama.

| Urutan | Langkah | Perintah atau Action | Tujuan |
| --- | --- | --- | --- |
| 1 | Checkout repository | actions/checkout@v4 | Mengambil source code repository pada commit pemicu |
| 2 | Set up Java 21 | actions/setup-java@v5 | Menyiapkan JDK 21 Temurin untuk Gradle 9.3.1 dan AGP 9.1.0 |
| 3 | Set up Flutter | subosito/flutter-action@v2 | Memasang Flutter 3.47.2 saluran stable dengan cache aktif |
| 4 | Install dependencies | flutter pub get | Mengunduh dependensi sesuai pubspec.yaml dan pubspec.lock |
| 5 | Check Dart formatting | dart format --output=none --set-exit-if-changed . | Memastikan seluruh file Dart mematuhi format standar |
| 6 | Run static analysis | flutter analyze --fatal-infos | Gagal jika ditemukan error, warning, maupun info lint |
| 7 | Run tests with coverage | flutter test --coverage -r expanded | Menjalankan 9 unit dan widget test serta menghasilkan lcov.info |
| 8 | Build Android release APK | flutter build apk --release | Menghasilkan app-release.apk untuk uji internal |
| 9 | Build Android release AAB | flutter build appbundle --release | Menghasilkan app-release.aab untuk alur distribusi Google Play |
| 10 | Summarize artifacts | ls -lh APK, AAB, lcov.info | Mencatat ukuran artefak ke GITHUB_STEP_SUMMARY |
| 11 | Upload artifacts | actions/upload-artifact@v4 | Menyimpan APK, AAB, dan lcov.info sebagai week13-android-builds selama 7 hari |

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 13-week-13-ci-cd-automation/cicd_task_app)
2. Unduh dependensi package (flutter pub get)
3. Periksa format kode (dart format --output=none --set-exit-if-changed .)
4. Jalankan analisis statis ketat (flutter analyze --fatal-infos)
5. Jalankan seluruh pengujian dan cakupan kode (flutter test --coverage)
6. Untuk memicu pipeline di GitHub Actions, lakukan push atau pull request pada file di dalam 13-week-13-ci-cd-automation/ atau jalankan manual lewat tombol Run workflow (workflow_dispatch) pada tab Actions

HASIL PRAKTIKUM DAN BUKTI EKSEKUSI PIPELINE

1. Verifikasi lokal sebelum push menghasilkan 0 perubahan format, 0 isu pada flutter analyze --fatal-infos, 9 dari 9 pengujian lulus (6 unit test validasi dan semantic versioning serta 3 widget test CI/CD Task Board), dan cakupan baris mencapai 116 dari 122 baris (95.1%).

| File | Baris Terjangkau | Persentase |
| --- | --- | --- |
| lib/domain/task_item.dart | 5 / 6 | 83.3% |
| lib/domain/task_validator.dart | 32 / 32 | 100.0% |
| lib/main.dart | 5 / 7 | 71.4% |
| lib/presentation/ci_task_page.dart | 74 / 77 | 96.1% |
| Total Keseluruhan | 116 / 122 | 95.1% |

![Hasil verifikasi CI lokal dart format, flutter analyze, dan flutter test](screenshots/w13-local-ci-checks.png)

2. Eksekusi nyata pipeline Week 13 Flutter CI di GitHub Actions menunjukkan manfaat pemeriksaan otomatis sejak commit pertama hingga berhasil hijau:

- Run #1 (commit 9fe491d): gagal pada langkah Run static analysis karena runner memakai Flutter stable terbaru (3.50.4) yang menandai perbedaan analyzer dibanding lingkungan lokal (3.47.2), sekaligus memberi peringatan bahwa actions/setup-java@v4 sudah deprecated.
- Run #2 (commit d9ba0fd): parameter useMaterial3: true yang tidak lagi diperlukan dihapus dan setup-java dinaikkan ke @v5, namun perbedaan versi SDK pada runner tanpa pinning masih membuat langkah analisis gagal.
- Run #3 (commit 18592fc7af20ae50a53a3bf41823a16ed742b769): versi Flutter dikunci ke flutter-version: '3.47.2' pada channel stable agar identik dengan lingkungan pengembangan, lalu seluruh langkah dari format, analisis, test, build APK, build AAB, hingga upload artefak berhasil lulus hijau.

![Daftar riwayat run Week 13 Flutter CI di tab Actions GitHub](screenshots/w13-github-actions-runs.png)

3. Ringkasan eksekusi Run #3 (URL: https://github.com/navertp/244107020103-mobile-course/actions/runs/51559111937):

- Status: Success
- Commit: 18592fc (18592fc7af20ae50a53a3bf41823a16ed742b769) pada branch main
- Total durasi workflow: 4m 52s (job Format, Analyze, Test & Build Android: 4m 43s)
- Artefak yang dihasilkan: week13-android-builds berukuran 66.8 MB (digest sha256:05cab10d49e1643cf4a642a74b6de918aa6918214169cc551ef4374d40b4455d) berisi app-release.apk, app-release.aab, dan coverage/lcov.info

![Ringkasan sukses Run #3 dan artefak week13-android-builds di GitHub Actions](screenshots/w13-github-actions-summary.png)

RENCANA VERSI BERIKUTNYA DAN KEAMANAN SECRETS

1. Rencana Versi Berikutnya (Semantic Versioning)

- Versi saat ini di pubspec.yaml: 1.0.0+1 (rilis awal dengan pipeline CI, validasi checklist, dan artefak build Android).
- Versi berikutnya yang direncanakan: 1.1.0+2 dengan Git tag v1.1.0 untuk penambahan fitur persisten lokal (penyimpanan checklist di SQLite) dan konfigurasi release signing terpisah.
- Jika ada perbaikan bug kecil sebelum fitur minor selesai, gunakan 1.0.1+2 (tag v1.0.1) dan pastikan build number selalu naik setiap kali menghasilkan artefak rilis baru.

2. Panduan Penyiapan GitHub Secrets untuk Signing Rilis Produksi

Workflow CI saat ini membangun APK dan AAB dengan signing debug bawaan Flutter agar aman dijalankan pada pull request dan push biasa tanpa mengekspos keystore produksi. Apabila proyek dilanjutkan ke tahap rilis Play Store, siapkan workflow rilis terpisah (dipicu oleh tag v* atau workflow_dispatch pada environment terlindungi) dengan menyimpan secrets berikut di Settings > Secrets and variables > Actions:

- ANDROID_KEYSTORE_BASE64: isi file upload-keystore.jks yang di-encode ke Base64
- ANDROID_STORE_PASSWORD: password keystore
- ANDROID_KEY_PASSWORD: password key alias
- ANDROID_KEY_ALIAS: nama alias key (contoh: upload)

3. Risiko Keamanan yang Masih Perlu Ditangani

- Build rilis pada workflow CI saat ini masih memakai debug signing key di android/app/build.gradle.kts sehingga artefak app-release.aab belum dapat diunggah langsung ke Google Play Console.
- Konfigurasi yang diteruskan lewat --dart-define seperti APP_ENV tetap tersimpan dalam biner aplikasi sehingga tidak boleh diisi credential atau API key privat.
- Peringatan runtime Node.js 20 pada actions/checkout@v4 dan actions/upload-artifact@v4 perlu dipantau agar segera dinaikkan ke versi mayor terbaru yang mendukung Node.js 24 secara native ketika tersedia stabil.
- Sebelum rilis produksi, perlu ditambahkan langkah proteksi branch main (required status check pada job Format, Analyze, Test & Build Android) agar kode yang gagal CI tidak bisa di-merge secara manual.

REFLEKSI

Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?

  Pipeline otomatis langsung menangkap dua masalah nyata sebelum artefak rilis sempat dibuat. Pertama, perbedaan versi Flutter SDK pada runner (3.50.4 dibandingkan 3.47.2 di lokal) menyebabkan pemeriksaan ketat flutter analyze --fatal-infos gagal hingga versi SDK dikunci secara eksplisit dan parameter ThemeData.useMaterial3 yang tidak perlu dibersihkan. Kedua, GitHub Actions memberi peringatan bahwa actions/setup-java@v4 sudah usang sehingga segera diperbarui ke @v5. Tanpa CI otomatis, ketidakcocokan versi SDK antar mesin pengembang dan server build baru akan terasa saat mendekati rilis.

Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?

  Untuk menyelidiki build yang gagal secara cepat, informasi utama yang dibutuhkan adalah commit SHA dan branch pemicu, nama langkah spesifik yang gagal beserta exit code-nya, versi alat di runner (versi Flutter, Dart, Java, dan Gradle), pesan error atau stack trace lengkap dari log step tersebut, serta anotasi warning atau deprecation dari GitHub Actions. Dengan mencocokkan versi SDK dan log langkah yang gagal, penyebab masalah bisa direproduksi ulang di lingkungan lokal secara tepat tanpa menebak-nebak.

Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?

  Meskipun seluruh langkah CI lulus hijau dan artefak APK maupun AAB berhasil dibuat, beberapa hal tetap memerlukan peninjauan dan persetujuan manual sebelum rilis ke pengguna. Hal tersebut meliputi pemasangan dan pengujian langsung APK pada perangkat fisik nyata untuk memeriksa tampilan, izin aplikasi, serta alur pengguna, pemeriksaan konfigurasi release signing dengan keystore produksi yang benar, peninjauan catatan rilis dan kenaikan versionName serta versionCode, verifikasi keamanan agar tidak ada secret atau konfigurasi debug tertinggal, serta persetujuan akhir sebelum publikasi ke Google Play Store.
