TUJUAN

Mengintegrasikan satu fitur AI nyata (Asisten AI Kampus berbasis Google Gemini API) ke dalam aplikasi campus_notify hasil Clean Architecture Minggu 7 dengan memperhatikan keamanan API key, perlindungan privasi pengguna, pengendalian biaya request, tampilan streaming response, dan fallback offline saat layanan AI tidak tersedia.

FITUR UTAMA

- Chat interface Asisten AI Kampus di rute /ai-chat dengan quick prompt suggestions dan streaming response
- Integrasi Google Gemini REST API (gemini-3.5-flash-lite) dengan system prompt berbahasa Indonesia (maksimal 3 kalimat)
- Penyimpanan API key aman di FlutterSecureStorage (menu Pengaturan API Key) serta dukungan --dart-define-from-file=.env tanpa hardcode di kode Dart
- Sensor privasi otomatis (sanitizeSensitiveData) yang menyensor NIK 16 digit, nomor telepon, dan alamat email sebelum dikirim ke AI API
- Pengendalian biaya: validasi panjang prompt (maksimal 500 karakter), cache respons lokal untuk pertanyaan berulang, dan batas kuota harian (20 request)
- Mode fallback offline otomatis saat API gagal atau switch offline diaktifkan agar aplikasi tetap responsif tanpa error mentah

STACK TEKNOLOGI

- Flutter
- Dart
- flutter_riverpod
- go_router
- dio
- flutter_secure_storage
- firebase_core, firebase_messaging, flutter_local_notifications
- Google Gemini API (gemini-3.5-flash-lite)

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 10-week-10-ai-feature-integration/campus_notify)
2. Salin template environment (.env.example menjadi .env) lalu isi GEMINI_API_KEY dengan API key Anda
3. Unduh dependensi package (flutter pub get)
4. Jalankan aplikasi di perangkat fisik atau emulator (flutter run --dart-define-from-file=.env)
5. Alternatif: jalankan flutter run biasa lalu masukkan API key melalui ikon kunci di halaman Asisten AI Kampus (disimpan di FlutterSecureStorage)
6. Verifikasi kualitas kode (flutter analyze) dan pengujian (flutter test)

Catatan keamanan: file .env sudah masuk .gitignore dan tidak di-commit ke Git.

MINI PROJECT

Integrasikan fitur AI ke project yang sudah ada (campus_notify) lengkap dengan dokumentasi prompt, bukti mesin hijau, mitigasi risiko, dan screenshot di perangkat:

1. Integrasi fitur Chat Asisten AI Kampus ke campus_notify (akses dari halaman Home menuju /ai-chat) dengan respons live Gemini API, sensor privasi otomatis, cache lokal, dan fallback offline.

Dari halaman Home Campus Notify, pengguna memilih menu Asisten AI Kampus untuk membuka layar chat. Saat pengguna memilih pertanyaan atau mengetik pesan (termasuk pengujian nomor HP yang otomatis disensor menjadi [TELEPON_DISENSOR]), jawaban Gemini ditampilkan secara streaming dan disimpan di cache lokal. Saat mode offline aktif atau API gagal, aplikasi langsung beralih ke fallback lokal dengan label Fallback offline.

![Halaman Home dengan menu Asisten AI Kampus](screenshots/w10-app-home.png)

![Respons live Gemini API dan sensor privasi otomatis](screenshots/w10-app-chat-live.png)

![Respons dari cache lokal dan mode fallback offline](screenshots/w10-app-chat-fallback.png)

2. Dokumentasi system prompt, user prompt, arsitektur fitur AI, dan output awal AI di docs/ai-log.md.

Seluruh rancangan prompt sistem, 4 skenario user prompt, output nyata HTTP 200 dari Gemini API, serta catatan penyesuaian model (gemini-pro dan gemini-2.5-flash yang deprecated diperbarui ke gemini-3.5-flash-lite) dan pemindahan API key ke header x-goog-api-key terdokumentasi di docs/ai-log.md.

![System prompt dan struktur Clean Architecture fitur AI](screenshots/w10-prompt-arsitektur.png)

3. Bukti mesin hijau: flutter analyze, dart format, dan flutter test lulus tanpa error.

![Hasil analyze, format, dan 46 test lulus](screenshots/w10-mesin-hijau.png)

Pemeriksaan keamanan dan sterilitas membuktikan domain bebas import Flutter, Dio, SQLite, atau Firebase (0 temuan), tidak ada API key hardcoded di lib/ (0 temuan), dan file .env terabaikan oleh .gitignore.

![Verifikasi sterilitas domain, zero secret hardcoded, dan gitignore .env](screenshots/w10-keamanan-grep.png)

4. Tabel risiko dan mitigasi privasi serta biaya AI API.

| Risiko | Mitigasi yang Diterapkan |
| --- | --- |
| Bocor API key di repositori atau log URL | API key tidak pernah hardcoded, disimpan di FlutterSecureStorage atau .env (di-ignore Git), dan dikirim lewat header x-goog-api-key bukan query string URL |
| Bocor data pribadi pengguna ke pihak ketiga | Fungsi sanitizeSensitiveData menyensor otomatis NIK 16 digit, nomor HP, dan email sebelum prompt dikirim ke AI API |
| Biaya API membengkak atau spam request | Prompt dibatasi maksimal 500 karakter, jawaban pertanyaan yang sama disajikan dari cache lokal, dan kuota harian dibatasi 20 request |
| Layanan AI error, rate limit 429, atau offline | Kesalahan DioException dipetakan ke Failure ramah pengguna dan langsung menyajikan jawaban fallback lokal melalui buildOfflineFallback |
| Respons AI terlalu panjang atau keluar konteks | System prompt membatasi persona asisten kampus berbahasa Indonesia maksimal 3 kalimat serta maxOutputTokens 256 |

5. Struktur folder portfolio 10-week-10-ai-feature-integration/ berisi campus_notify/ (lib/, test/, .env.example, .gitignore), docs/ai-log.md, screenshots/, dan README.md.

HASIL TEST

```text
flutter analyze -> No issues found! (ran in 4.3s)
dart format --set-exit-if-changed lib test -> Formatted 37 files (0 changed) in 0.16 seconds.
flutter test -> 00:08 +46: All tests passed!
```

Rincian 46 test yang lulus:
- test/ai_assistant_test.dart: 9 test (sensor PII NIK/HP/email, validasi kosong dan > 500 karakter, cache lokal, batas kuota harian, fallback saat API error, mode offline, dan 2 widget test AiChatPage)
- test/auth_push_test.dart: 29 test
- test/login_test.dart: 3 test
- test/setup_push_test.dart: 4 test
- test/widget_test.dart: 1 test placeholder

REFLEKSI

Fitur AI mana yang Anda integrasikan dan mengapa?

  Saya mengintegrasikan fitur Chat Asisten AI Kampus berbasis Google Gemini API (gemini-3.5-flash-lite) ke dalam aplikasi campus_notify. Fitur ini paling relevan dengan kebutuhan mahasiswa karena melengkapi pengumuman kampus dengan asisten tanya jawab cepat seputar jadwal kuliah, KRS, dan beasiswa, sekaligus melatih penerapan Clean Architecture, streaming response, cache, dan fallback pada integrasi LLM nyata.

Bagaimana Anda melindungi privasi pengguna saat menggunakan AI API?

  Pertama, API key tidak ditaruh di kode sumber, melainkan di FlutterSecureStorage atau file .env yang diabaikan Git, dan dikirim melalui header x-goog-api-key agar tidak tercetak di log URL. Kedua, sebelum teks pengguna dikirim ke server Gemini, fungsi murni sanitizeSensitiveData di layer domain otomatis menyensor pola NIK 16 digit, nomor telepon Indonesia, dan alamat email menjadi placeholder. Ketiga, system prompt menegaskan larangan meminta data pribadi sensitif.

Fallback apa yang Anda sediakan jika layanan AI error?

  Saat terjadi error jaringan, timeout, API key belum diatur, rate limit 429, batas kuota harian tercapai, atau pengguna mengaktifkan switch mode offline, use case AskAssistant tidak melempar exception mentah ke UI. Aplikasi menampilkan pesan pemberitahuan singkat yang ramah pengguna sekaligus memberikan jawaban fallback lokal berbasis topik kampus (jadwal, KRS, beasiswa, atau panduan umum) dengan penanda Fallback offline pada gelembung pesan.

Satu hal yang Anda pelajari tentang UX fitur AI di mobile?

  Latensi jaringan dan ketidakpastian respons AI sangat terasa di layar ponsel. Menyediakan quick prompt chips agar pengguna tidak bingung memulai, menampilkan indikator mengetik dengan efek streaming bertahap, memberi penanda jelas saat jawaban berasal dari cache lokal atau fallback offline, serta menjaga tombol tetap responsif saat error membuat pengalaman pengguna jauh lebih nyaman dan dapat dipercaya.
