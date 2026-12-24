AI CHALLENGE: PROMPT, USULAN AWAL, KEPUTUSAN, VERIFIKASI

Dokumen ini menyimpan prompt, usulan awal, keputusan final, dan hasil verifikasi nyata untuk AI Challenge Minggu 7.

A. PROMPT AI CHALLENGE (DISALIN PERSIS DARI JOBSHEET)

```
Project Flutter saya: campus_notify (auth + FCM + daftar pengumuman).
Kondisi kini: folder lib/{data, providers, pages, messaging},
repository tercampur dengan implementasi, widget memanggil Dio langsung.
Tugas:
1. Usulkan struktur feature-first Clean Architecture
   (presentation/domain/data) untuk fitur auth + announcements.
2. Untuk tiap file lama, sebutkan tujuan barunya (pindah/pecah/hapus).
3. Tandai bagian yang over-engineering bila diterapkan ke CRUD sederhana,
   dan kapan use case benar-benar dibutuhkan vs repository langsung.
4. Tunjukkan wiring DI dengan Riverpod (tanpa package DI tambahan).
Jelaskan trade-off setiap keputusan.
```

B. OUTPUT AWAL AI (SUDUT PANDANG USULAN SEBELUM IMPLEMENTASI)

Usulan struktur:

```
lib/
  core/
    failures.dart        # Failure murni Dart
    format.dart          # routeFromMessage, shortToken (fungsi murni)
  shared/
    network/
      api_client.dart    # Dio terpusat + refresh 401
      api_errors.dart    # DioException -> Failure
    storage/
      token_store.dart   # secure storage lintas fitur
    providers.dart       # tokenStoreProvider, dioProvider
  features/
    auth/
      domain/
        entities/auth_session.dart
        repositories/auth_repository.dart
        usecases/login.dart
      data/
        repositories/auth_repository_impl.dart
      presentation/
        providers/auth_providers.dart
        pages/login_page.dart
    announcements/
      domain/
        entities/device_registration.dart
        repositories/device_repository.dart
        repositories/push_gateway.dart
        usecases/setup_push.dart
      data/
        models/device_registration_model.dart
        repositories/device_repository_impl.dart
        firebase_push_gateway.dart
        push_handlers.dart
      presentation/
        providers/push_providers.dart
        pages/home_page.dart
        pages/announcement_page.dart
  main.dart
  routes.dart
```

Tujuan baru tiap file lama:

| File lama | Tujuan baru |
| --- | --- |
| lib/main.dart | Composition root: Firebase, container, router lokal, bootstrap push. |
| lib/routes.dart | Konstanta rute + createRouter(isLoggedIn, refreshListenable); routeFromMessage pindah ke core/format.dart; AppRoutes dihapus. |
| lib/core/failures.dart | Tetap di core; tambah AuthFailure. |
| lib/data/api_client.dart | Pindah ke shared/network/api_client.dart; menerima callback refresh, bukan AuthRepository konkret. |
| lib/data/api_errors.dart | Pindah ke shared/network/api_errors.dart; DioException -> Failure; AppError dihapus. |
| lib/data/auth_repository.dart | Pecah menjadi entity AuthSession, interface AuthRepository (domain), dan AuthRepositoryImpl (data). |
| lib/data/token_store.dart | Pindah ke shared/storage/token_store.dart; tambah simpan/baca token FCM. |
| lib/features/notes/domain/entities/note.dart | Hapus; stub contoh jobsheet, bukan fitur campus_notify. |
| lib/features/notes/domain/entities/repositories/note_repository.dart | Hapus; stub rusak dan tidak dipakai. |
| lib/messaging/push_service.dart | Pecah menjadi PushGateway, DeviceRepository, SetupPush (domain); FirebasePushGateway, DeviceRepositoryImpl, push_handlers (data); state token dan pending route menjadi provider. |
| lib/pages/login_page.dart | Pindah ke features/auth/presentation/pages; menampilkan pesan Failure. |
| lib/pages/home_page.dart | Pindah ke features/announcements/presentation/pages; membaca provider, bukan infrastruktur. |
| lib/pages/announcement_page.dart | Pindah ke features/announcements/presentation/pages; isi tetap. |
| lib/providers/auth_provider.dart | Pindah ke features/auth/presentation/providers/auth_providers.dart; notifier + DI. |
| test/auth_push_test.dart | Impor disesuaikan ke core/format.dart dan shared/network/api_errors.dart; maksud test dipertahankan. |
| test/widget_test.dart | Tetap sebagai placeholder agar maksud test tidak berubah. |

Bagian yang over-engineering bila diterapkan ke fitur sekecil ini:

1. Use case untuk setiap CRUD satu baris: Logout, IsLoggedIn, GetToken. Ini hanya meneruskan panggilan dan menambah file tanpa aturan bisnis.
2. Satu interface raksasa AppRepository untuk auth + announcements. Melanggar Interface Segregation dan memaksa fake test mengimplementasikan method yang tidak dipakai.
3. Lapisan mapper untuk AuthSession padahal token disimpan sebagai dua string, bukan JSON. Model baru diperlukan bila ada representasi luar (JSON/SQLite).
4. Package DI tambahan (get_it, injectable) atau Either (fpdart/dartz). Riverpod dan record Dart sudah cukup; paket baru juga dilarang di tugas ini.
5. Memecah setiap widget menjadi file terpisah atau menambah controller per halaman tanpa kebutuhan.
6. Failure per fitur (AuthFailure, PushFailure, DeviceFailure, dan seterusnya) bila tiga Failure umum sudah cukup.

Kapan use case benar-benar dibutuhkan:

- Operasi menggabungkan lebih dari satu repository (SetupPush memakai PushGateway + DeviceRepository).
- Ada aturan bisnis yang harus diuji tanpa UI/data (validasi email dan panjang kata sandi pada Login).
- Operasi dipakai beberapa presentation atau perlu urutan langkah yang konsisten (izin -> token -> deduplikasi -> POST -> subscribe).
- Ada kebutuhan audit/observability atau kompensasi saat sebagian langkah gagal.

Kapan repository langsung ke notifier cukup:

- CRUD satu baris: logout, baca status login, baca daftar, simpan satu nilai.
- Tidak ada aturan bisnis tambahan dan tidak ada gabungan repository.
- Notifier tetap bergantung pada interface domain, bukan implementasi data.

C. TABEL USULAN AI VS KEPUTUSAN FINAL

| Usulan AI | Keputusan final | Alasan |
| --- | --- | --- |
| Feature-first untuk auth dan announcements | Dipakai | Dua fitur nyata pada aplikasi; tiap fitur terisolasi sehingga mudah dipahami, diuji, atau dikembangkan terpisah. |
| Hapus fitur notes | Dipakai | Notes hanya stub jobsheet, rusak, dan bukan perilaku campus_notify. |
| core/failures.dart + AuthFailure | Dipakai | Failure tetap murni Dart; AuthFailure membedakan kesalahan kredensial dari jaringan. |
| core/format.dart untuk routeFromMessage dan shortToken | Dipakai | Fungsi murni dapat diuji tanpa widget, Firebase, atau router. |
| Formatting tanggal di core/format.dart | Tidak berlaku | campus_notify belum menampilkan tanggal; membuat fungsi tanpa pemakaian adalah kode mati. |
| Interface repository di domain, impl di data | Dipakai | Arah dependensi presentation -> domain <- data. |
| Use case Login | Dipakai | Validasi email dan kata sandi adalah aturan bisnis yang diuji terpisah. |
| Use case SetupPush | Dipakai | Menggabungkan PushGateway dan DeviceRepository serta punya urutan langkah. |
| Use case Logout dan IsLoggedIn | Ditolak | CRUD satu baris; cukup repository langsung dari notifier. |
| AppError terpisah di api_errors | Ditolak/disederhanakan | Failure domain sudah cukup; UI hanya perlu message. |
| Entity AuthSession dengan model JSON | Disederhanakan | Token disimpan sebagai dua nilai di secure storage; belum ada JSON yang perlu dipetakan. |
| Model DeviceRegistrationModel.toJson & toEntity | Dipakai | Satu-satunya mapping payload POST /devices dan konversi eksplisit ke entity domain. |
| pendingDeepLink sebagai variabel global | Diganti provider | State UI harus reaktif; tap background isolate disimpan di secure storage karena tidak bisa mengakses provider. |
| fcmTokenNotifier sebagai ValueNotifier global | Diganti provider | Notifier Riverpod menjadi satu sumber state dan wiring. |
| dioProvider di shared | Dipakai dengan seam override | shared tidak boleh mengimpor fitur (akan siklik); refresh token di-wire dari main lewat tokenRefresherProvider. |
| HomePage mengimpor authStateProvider untuk logout | Dipakai | Akses lintas fitur dibatasi di lapisan provider state saja, tanpa mengimpor entity atau implementasi data fitur lain. |
| Api client menangkap semua kegagalan refresh | Dipakai | Sesi dibersihkan bila refresh mati, termasuk saat refresh melempar Failure non-Dio. |
| Error login dikembalikan sebagai String dari notifier | Dipakai | UI hanya menerima message; tidak ada exception mentah. |
| Widget memakai provider untuk semua aksi | Dipakai | Tidak ada `new Repository()` atau Dio di presentation. |

D. AI VERIFICATION CHECKLIST (LIMA POIN)

1. Apakah interface repository tinggal di domain dan implementasi di data?
Ya. Interface: lib/features/auth/domain/repositories/auth_repository.dart, lib/features/announcements/domain/repositories/device_repository.dart, lib/features/announcements/domain/repositories/push_gateway.dart. Implementasi: lib/features/auth/data/repositories/auth_repository_impl.dart, lib/features/announcements/data/repositories/device_repository_impl.dart, lib/features/announcements/data/firebase_push_gateway.dart. Tidak ada interface dan implementasi dalam satu folder.

2. Apakah domain bebas import Flutter/Dio/SQLite/Firebase?
Ya, berdasarkan grep, bukan pembacaan sekilas. Perintah dan hasil ada di bagian E. Hasil: 0.

3. Apakah AI membuat use case untuk tiap CRUD satu-baris?
Tidak. Hanya dua use case: Login dan SetupPush. Logout dan isLoggedIn dipanggil langsung dari AuthNotifier ke AuthRepository. Alasan tertulis: keduanya satu baris, tanpa aturan bisnis, tanpa gabungan repository.

4. Apakah entity bebas mapping?
Ya. AuthSession hanya access/refresh; DeviceRegistration hanya fcmToken/platform. Satu-satunya mapping adalah DeviceRegistrationModel.toJson() di data/models. AuthSession tidak punya model karena tidak ada JSON yang dipetakan.

5. Apakah wiring DI terpusat di provider dan widget tidak menginstansiasi repository?
Ya. authRepositoryProvider dan loginProvider ada di auth_providers.dart; deviceRepositoryProvider, pushGatewayProvider, setupPushProvider ada di push_providers.dart. Pencarian `Repository\(|Dio\(BaseOptions` pada presentation menghasilkan 0. Tidak ada widget yang menulis AuthRepositoryImpl atau DeviceRepositoryImpl.

Keputusan final dan alasan teknis dirangkum pada tabel C di atas, termasuk bagian usulan AI yang ditolak atau disederhanakan beserta trade-off-nya.

E. HASIL TIGA PENCARIAN VERIFIKASI (TAHAP 7)

Lingkungan: Windows PowerShell, rg tidak terpasang, hanya folder yang ada yang dicari.

1. Presentation steril dari akses data mentah

Perintah:
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode'

Output: (tidak ada output)
Jumlah temuan: 0.

2. Tiga pencarian Praktikum 1 diulang pada presentation

Perintah 2a:
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|http\.|openDatabase|SharedPreferences\.getInstance|FlutterSecureStorage'
Output: (tidak ada output). Jumlah: 0.

Perintah 2b:
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'DateFormat|jsonDecode|\.toIso8601String'
Output: (tidak ada output). Jumlah: 0.

Perintah 2c:
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Repository\(|Dio\(BaseOptions'
Output: (tidak ada output). Jumlah: 0.

3. Domain dan core steril dari framework/package

Perintah:
Get-ChildItem lib\features\*\domain, lib\core -Recurse -Filter *.dart | Select-String -Pattern "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase"

Output: (tidak ada output)
Jumlah temuan: 0.

Catatan: sebelum refactor, pencarian 3 menemukan lib\providers\auth_provider.dart baris 7 (AuthRepository()). Sesudah refactor, file dan folder lama dihapus, dan instansiasi hanya ada di provider DI.
