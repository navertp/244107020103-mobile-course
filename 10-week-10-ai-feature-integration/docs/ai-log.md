AI LOG MINGGU 10 - INTEGRASI FITUR AI (ASISTEN AI KAMPUS)

Dokumen ini mencatat perancangan prompt sistem, user prompt, arsitektur
integrasi Google Gemini API, verifikasi API nyata, perlindungan privasi dan
biaya, serta keputusan teknis pada fitur Asisten AI Kampus di campus_notify.

1. PROMPT DESIGN (SISTEM, USER, KONTEKS, BATAS)

1.1 System Prompt (lib/features/ai_assistant/domain/usecases/ask_assistant.dart)

```text
Kamu asisten kampus ramah untuk mahasiswa. Jawab dalam Bahasa Indonesia
secara ringkas, jelas, dan sopan (maksimal 3 kalimat). Jangan meminta
atau menyebutkan data pribadi sensitif seperti NIK, nomor telepon, atau alamat.
```

1.2 Contoh User Prompt yang Diuji

1. Prompt normal (quick suggestion):
   `Tips mengatur jadwal kuliah`
2. Prompt mengandung data pribadi sensitif (pengujian sensor PII):
   `Info jadwal kuliah saya, HP 081234567890`
   -> Sebelum dikirim ke API otomatis disensor menjadi:
   `Info jadwal kuliah saya, HP [TELEPON_DISENSOR]`
3. Prompt berulang (pengujian cache lokal):
   Mengirim ulang `Tips mengatur jadwal kuliah` -> dijawab langsung dari cache
   lokal (`Dari cache lokal`) tanpa memanggil API ulang (kuota tidak berkurang).
4. Prompt pada mode offline fallback:
   `Cara mengisi KRS di kampus` dengan switch offline aktif -> dijawab oleh
   fallback lokal (`Fallback offline`) tanpa error merah.

1.3 Output Awal AI (Live HTTP 200 dari Gemini API)

Model yang dipakai: `gemini-3.5-flash-lite` melalui endpoint
`https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent`
dengan header `x-goog-api-key` (bukan query string `?key=` agar kunci tidak
muncul di log URL).

Contoh respons nyata untuk prompt `Tips mengatur jadwal kuliah`:

```text
Gunakan aplikasi kalender digital untuk mencatat jadwal kuliah dan tenggat
tugas secara rutin. Beri warna berbeda untuk setiap mata kuliah agar lebih
mudah dibaca dan tidak ada yang terlewat.
```

2. VERIFIKASI API & PENYESUAIAN DARI DRAFT CODELAB

1. Model kadaluarsa: contoh jobsheet memakai `gemini-pro` dan percobaan awal
   memakai `gemini-2.5-flash` mengembalikan HTTP 404 (`This model is no longer
   available to new users. Please update your code to use models/gemini-3.5-flash-lite`).
   Model diperbarui menjadi `gemini-3.5-flash-lite` dan dapat dikonfigurasi lewat
   `.env` (`GEMINI_MODEL`).
2. Keamanan pengiriman API key: contoh jobsheet menempel `?key=$apiKey` di URL.
   Diperbaiki menjadi header `x-goog-api-key` pada `GeminiAiRepositoryImpl`
   supaya kunci tidak tercetak pada log URL HTTP.
3. Penyimpanan API key aman: `AiKeyStore` membaca dari `FlutterSecureStorage`
   (`ai_api_key`) dengan fallback `String.fromEnvironment('GEMINI_API_KEY')` via
   `--dart-define-from-file=.env`. File `.env` masuk `.gitignore` dan hanya
   `.env.example` yang di-commit.
4. Arsitektur Clean Architecture tetap terjaga: `domain/` (`ChatMessage`,
   `AiRepository`, `AskAssistant`, `sanitizeSensitiveData`, `buildOfflineFallback`)
   murni Dart (0 import Flutter/Dio/Firebase). `data/` (`AiKeyStore`,
   `GeminiAiRepositoryImpl`) mengimplementasikan kontrak domain. `presentation/`
   (`AiChatNotifier`, `AiChatPage`) hanya mengelola state UI dan streaming teks.

3. PENGUJIAN OTOMATIS & STERILITAS

- `flutter analyze`: No issues found!
- `dart format --set-exit-if-changed lib test`: Formatted 37 files (0 changed).
- `flutter test`: 46/46 lulus (termasuk 9 unit & widget test fitur AI pada
  `test/ai_assistant_test.dart`: sensor PII NIK/HP/email, validasi kosong &
  > 500 karakter, cache lokal, batas kuota harian, fallback saat API error,
  mode offline, serta widget test `AiChatPage`).
- Grep sterilitas domain (`import 'package:(flutter|dio|sqflite|firebase)`): 0 temuan.
- Grep secret hardcoded (`AIza...` / `sk-...` di `lib/`): 0 temuan.
- Verifikasi `git check-ignore -v campus_notify/.env`: terabaikan oleh `.gitignore`.
