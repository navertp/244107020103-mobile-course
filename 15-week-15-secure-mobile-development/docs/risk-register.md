RISK REGISTER DAN AUDIT RANTAI PASOK

1. REGISTER RISIKO SISA DAN KEPUTUSAN

| ID | Risiko Sisa | Kategori OWASP | Likelihood | Impact | Keputusan | Alasan dan Rencana Pemantauan |
| --- | --- | --- | --- | --- | --- | --- |
| RSK-001 | Rotasi sertifikat CA server API dapat memutus koneksi aplikasi jika pin tidak diperbarui lebih dulu | M5 | Sedang | Tinggi | Dimigasi Bertahap | Menyimpan tanggal kedaluwarsa sertifikat (365 hari pada sertifikat uji), menambahkan backup pin sebelum rilis produksi, dan meninjau pin 60 hari sebelum kedaluwarsa |
| RSK-002 | Signing key produksi belum diinjeksi pada build lokal karena android/key.properties sengaja tidak disimpan di Git | M7 / M8 | Rendah | Tinggi | Dimigasi di CI Rilis | Build lokal memakai fallback debug hanya untuk verifikasi teknis, sedangkan rilis nyata wajib menggunakan keystore produksi dari GitHub Actions Secrets pada workflow rilis terbatas |
| RSK-003 | Analisis memori runtime pada perangkat yang di-root oleh pemiliknya sendiri tidak dapat dicegah 100 persen di sisi klien | M7 / M9 | Rendah | Sedang | Diterima Terdokumentasi | Sesuai prinsip jangan mempercayai klien, otorisasi dan deteksi anomali dilakukan di backend dengan access token berumur pendek karena memblokir penuh semua perangkat root/custom ROM berisiko false positive tinggi |
| RSK-004 | Perangkat uji mengaktifkan USB Debugging untuk keperluan pengembangan dan pengujian otomatis | M8 | Rendah | Rendah | Diterima di Lingkungan Uji | Hanya berlaku pada perangkat uji pengembang, sedangkan build release menonaktifkan android:debuggable sehingga adb shell run-as ditolak oleh OS |
| RSK-005 | Dependensi transitif tertentu memiliki versi mayor baru di luar constraint SDK Flutter saat ini (code_assets, hooks, record_use) | M2 | Rendah | Rendah | Diterima Sementara | Paket inti keamanan (flutter_secure_storage 11.2.0, dio 5.11.1, shared_preferences 2.5.6) sudah versi stabil terbaru, sedangkan dependensi transitif ditinjau ulang setiap rilis minor Flutter |

2. RINGKASAN AUDIT DEPENDENSI (SUPPLY CHAIN)

Hasil pemeriksaan flutter pub deps --style=compact pada secure_campus_app:

- Dependensi langsung utama:
  - flutter_secure_storage 11.2.0 (aktif terpelihara, menggunakan Android Keystore + AES-GCM tanpa Jetpack EncryptedSharedPreferences yang usang)
  - dio 5.11.1 (aktif terpelihara, mendukung custom SecurityContext untuk certificate pinning)
  - shared_preferences 2.5.6 (hanya digunakan untuk preferensi non-sensitif onboarding_seen dan theme_preference)
  - cupertino_icons 1.0.9 (aset ikon UI standar)
- Dependensi dev:
  - flutter_lints 6.0.0 dan flutter_test (SDK)
- Keputusan: seluruh dependensi berasal dari pub.dev resmi, terpelihara aktif, dan dikunci pada pubspec.lock. Tidak ditemukan paket tidak terverifikasi maupun dependensi kriptografi kustom.
