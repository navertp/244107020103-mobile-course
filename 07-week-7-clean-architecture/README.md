TUJUAN

campus_notify adalah aplikasi Flutter untuk login mahasiswa, menerima pengumuman kampus lewat FCM, dan membuka detail pengumuman dari notifikasi. Refactor Minggu 7 memindahkan kode yang sudah berjalan ke struktur feature-first Clean Architecture tanpa menambah fitur: auth dan announcements dipisah menjadi domain, data, dan presentation, dengan arah dependensi presentation -> domain <- data. Tujuan akhirnya bukan kerapian folder, melainkan kontrak domain yang stabil, infrastruktur yang bisa diganti, dan use case yang bisa diuji tanpa Firebase, Dio, atau secure storage sungguhan.

DIAGRAM LAYER & ARAH DEPENDENSI

```text
presentation (LoginPage, HomePage, AnnouncementPage, AuthNotifier, PushTokenNotifier, GoRouter)
      |
      v  bergantung ke (abstraksi & use case)
domain (AuthSession, DeviceRegistration, AuthRepository, DeviceRepository, PushGateway, Login, SetupPush, Failure)
      ^
      |  mengimplementasikan kontrak domain
data (AuthRepositoryImpl, DeviceRepositoryImpl, DeviceRegistrationModel, FirebasePushGateway, push_handlers)
      |
      v  infrastruktur lintas fitur
shared (api_client / Dio, api_errors, TokenStore / FlutterSecureStorage) & core (failures, format)
```

Aturan dependensi: `domain` dan `core` murni Dart (tidak mengimpor Flutter, Dio, SQLite, atau Firebase). `presentation` tidak menyentuh Dio atau `FlutterSecureStorage` secara langsung; seluruh wiring DI dipusatkan di provider Riverpod (`auth_providers.dart`, `push_providers.dart`, `shared/providers.dart`, dan `main.dart`).

FITUR UTAMA

- Login mock: email harus mengandung "@" dan kata sandi minimal 6 karakter.
- Guard GoRouter: pengguna yang belum login diarahkan ke /login; pengguna yang sudah login diarahkan ke /.
- Penyimpanan sesi di flutter_secure_storage (access token dan refresh token).
- Dio terpusat dengan header Authorization, refresh sekali saat 401, dan pembersihan sesi bila refresh gagal.
- Izin notifikasi, pengambilan FCM token, onTokenRefresh, de-duplikasi POST /devices, dan subscribe topik pengumuman-kampus.
- Notifikasi lokal saat aplikasi foreground; klik notifikasi background dan terminated membuka rute dari payload.
- Deep link menunggu authStateProvider.future selesai agar guard tidak memotong navigasi.
- Logout menghapus sesi dan mengembalikan pengguna ke halaman login.
- Token FCM hanya ditampilkan terpotong 12 karakter.

STACK TEKNOLOGI

- Flutter 
- Dart
- flutter_riverpod 
- go_router
- dio
- flutter_secure_storage 11.2.0.
- firebase_core 5.0.0 dan firebase_messaging
- flutter_local_notifications
- flutter_test dan flutter_lints

CARA MENJALANKAN

1. cd campus_notify
2. flutter pub get
3. flutter run
4. flutter analyze
5. flutter test

Catatan login mock: gunakan email yang mengandung "@" dan kata sandi minimal 6 karakter, misalnya mahasiswa@example.com dan rahasia. Tidak ada backend auth sungguhan; token yang disimpan adalah token mock.

MINI PROJECT

Refactor dilakukan pada project campus_notify yang sudah ada, bukan project baru. Dua fitur nyata dipisahkan dengan pola yang sama: auth sebagai fitur penuh dan announcements sebagai fitur kedua pada Refactoring Challenge nomor 1. Fitur notes dihapus karena hanya stub contoh jobsheet dan bukan bagian campus_notify. Status verifikasi: `flutter analyze` bersih (0 issues), 37 unit test lulus, seluruh grep sterilitas 0 temuan, dan perilaku runtime (login, pesan `Failure`, halaman home + FCM token terpotong, serta deep link `/pengumuman/3`) telah diuji langsung di perangkat Android fisik sebelum dan sesudah refactor.

1. Minimal 1 fitur penuh (`notes` atau `announcements`) terpisah menjadi `domain/` (entity, repository interface, use case, failure) + `data/` (model, repository impl) + `presentation/` (provider wiring, pages).

Penjelasan: auth memiliki AuthSession, AuthRepository (interface), Login (use case), AuthRepositoryImpl, auth_providers, dan LoginPage. announcements memiliki DeviceRegistration, DeviceRepository, PushGateway, SetupPush, DeviceRegistrationModel, DeviceRepositoryImpl, FirebasePushGateway, push_handlers, push_providers, HomePage, dan AnnouncementPage. core/failures.dart berisi Failure, LocalFailure, NetworkFailure, AuthFailure.

<img src="screenshots/p1-struktur-sebelum.png" width="200">


2. Dependency rule terbukti: sertakan hasil tiga grep sterilitas di README.

Perintah memakai PowerShell karena rg tidak terpasang. Folder lib/widgets tidak ada, jadi hanya folder yang ada yang dicari.

Sebelum refactor, pencarian 1 (widget menyentuh jaringan/database):

```
Get-ChildItem lib\pages -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|http\.|openDatabase|SharedPreferences\.getInstance|FlutterSecureStorage'
(tidak ada output)
Jumlah temuan: 0
```

<img src="screenshots/p1-grep-1-jaringan-db.png" width="600">

Sebelum refactor, pencarian 2 (logika bisnis/formatting di widget):

```
Get-ChildItem lib\pages -Recurse -Filter *.dart | Select-String -Pattern 'DateFormat|jsonDecode|\.toIso8601String'
(tidak ada output)
Jumlah temuan: 0
```

<img src="screenshots/p1-grep-2-logika-bisnis.png" width="600">

Sebelum refactor, pencarian 3 (instansiasi manual / DI bocor):

```
Get-ChildItem lib\pages, lib\providers -Recurse -Filter *.dart | Select-String -Pattern 'Repository\(|Dio\(BaseOptions'

lib\providers\auth_provider.dart:7:    Provider<AuthRepository>((ref) => AuthRepository());

Jumlah temuan: 1
```

<img src="screenshots/p1-grep-3-di-bocor.png" width="600">

Sesudah refactor, presentation steril dari akses data mentah:

```
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode'
(tidak ada output)
Jumlah temuan: 0
```

Sesudah refactor, tiga pencarian Praktikum 1 pada presentation:

```
Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|http\.|openDatabase|SharedPreferences\.getInstance|FlutterSecureStorage'
(tidak ada output)
Jumlah temuan: 0

Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'DateFormat|jsonDecode|\.toIso8601String'
(tidak ada output)
Jumlah temuan: 0

Get-ChildItem lib\features\*\presentation -Recurse -Filter *.dart | Select-String -Pattern 'Repository\(|Dio\(BaseOptions'
(tidak ada output)
Jumlah temuan: 0
```

Sesudah refactor, domain dan core steril dari framework/package:

```
Get-ChildItem lib\features\*\domain, lib\core -Recurse -Filter *.dart | Select-String -Pattern "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase"
(tidak ada output)
Jumlah temuan: 0
```

3. Behavior identik: screenshot before/after tiap fitur di folder screenshots/.

Penjelasan: screenshot before diambil dari build sebelum refactor dan screenshot after dari build sesudah refactor pada perangkat Android fisik yang sama dengan alur uji identik (halaman login, login tidak valid, login valid ke home + izin notifikasi + FCM token terpotong 12 karakter, serta deep link `/pengumuman/3`). Tampilan dan alur aplikasi identik; perbedaan yang diharapkan hanya pada pesan error login yang kini menampilkan `AuthFailure` ramah pengguna (`Email tidak valid. Sertakan tanda @.`) alih-alih `Exception:` mentah. Detail skenario uji manual ada di `docs/screenshot-checklist.md`.

Auth (login, login error, home):

<img src="screenshots/before-login.png" width="150"> <img src="screenshots/after-login.png" width="150">

<img src="screenshots/before-login-error.png" width="150"> <img src="screenshots/after-login-error.png" width="150">

<img src="screenshots/before-home.png" width="150"> <img src="screenshots/after-home.png" width="150">

Announcements (home token dan halaman pengumuman):

<img src="screenshots/before-home.png" width="150"> <img src="screenshots/after-home.png" width="150">

<img src="screenshots/before-pengumuman.png" width="150"> <img src="screenshots/after-pengumuman.png" width="150">

4. Sertakan minimal 2 test yang lulus (use case sukses + failure dengan repository palsu).

Penjelasan: test domain memakai fake yang mengimplementasikan interface, tanpa SQLite, Dio, atau Firebase sungguhan. `test/login_test.dart` (3 test) menguji `Login` sukses, email tanpa `@`, dan kata sandi kurang dari 6 karakter. `test/setup_push_test.dart` (4 test) menguji izin ditolak, token sama tidak POST ulang, token baru didaftarkan lalu subscribe, dan gagal daftar tidak menggagalkan subscribe. `test/auth_push_test.dart` (29 test) menguji fungsi murni `routeFromMessage`, `shortToken`, `announcementRoute`, `FakeTokenStore`, `friendlyMessage`, `failureFromDio`, serta pemetaan `DeviceRegistrationModel` (`toJson` dan `toEntity`). `test/widget_test.dart` (1 test) dipertahankan sebagai placeholder.

Hasil baseline sebelum refactor: 26 test lulus.

```
00:00 +26: All tests passed!
```

<img src="screenshots/p1-baseline-test.png" width="600">

Hasil sesudah refactor: 37 test lulus.

```
00:00 +37: All tests passed!
```

<img src="screenshots/after-test.png" width="600">

5. Kerjakan AI Challenge dan dokumentasikan prompt, tabel usulan-vs-keputusan-final, dan alasan teknis di docs/.


<img src="screenshots/ai-prompt.png" width="400">

6. Push ke repository portfolio pada folder `07-week-7-clean-architecture/` (atau lanjutkan folder minggu asal + catat refactor di README) dengan struktur `lib/`, `test/`, `docs/`, `README.md`, dan `screenshots/`. README menjelaskan tujuan, diagram layer + arah dependensi, fitur utama, stack teknologi, cara menjalankan, dan hasil yang dicapai.


<img src="screenshots/after-struktur.png" width="200">

AUDIT PRAKTIKUM 1 (RINGKAS)

| File lama | Layer saat itu | Masalah utama |
| --- | --- | --- |
| lib/messaging/push_service.dart | data + presentation + domain tercampur | Dio sendiri, secure storage langsung, token/pending route global, state UI dan navigasi dalam satu file 369 baris. |
| lib/data/auth_repository.dart | data + kontrak tercampur | Entity, interface, dan implementasi satu file; melempar Exception mentah. |
| lib/providers/auth_provider.dart | presentation (state) | Notifier mengurus repository dan penyimpanan token; baris 7 menginstansiasi AuthRepository(). |
| lib/pages/home_page.dart | presentation | Mengimpor infrastruktur push_service dan membaca ValueNotifier global. |
| lib/pages/login_page.dart | presentation | Menampilkan error exception mentah. |
| lib/data/api_client.dart | data | Tidak dipakai siapa pun; menerima repository konkret. |
| lib/data/api_errors.dart | data | AppError menduplikasi Failure; pemetaan belum ke domain. |
| lib/features/notes | domain (stub) | Bukan bagian campus_notify; impor rusak; dihapus. |
| lib/routes.dart | presentation/navigasi | Mencampur konstanta, fungsi murni, dan AppRoutes deprecated. |
| lib/main.dart | composition root | Container/router global; bootstrap bercampur. |

Tabel pemetaan file lama ke baru:

| File lama | File baru | Tindakan |
| --- | --- | --- |
| lib/data/api_client.dart | lib/shared/network/api_client.dart | Pindah; refresh lewat callback. |
| lib/data/api_errors.dart | lib/shared/network/api_errors.dart | Pindah; DioException -> Failure; AppError dihapus. |
| lib/data/token_store.dart | lib/shared/storage/token_store.dart | Pindah; tambah token FCM. |
| lib/data/auth_repository.dart | lib/features/auth/domain/entities/auth_session.dart, domain/repositories/auth_repository.dart, data/repositories/auth_repository_impl.dart | Pecah. |
| lib/providers/auth_provider.dart | lib/features/auth/presentation/providers/auth_providers.dart | Pindah; notifier + DI. |
| lib/pages/login_page.dart | lib/features/auth/presentation/pages/login_page.dart | Pindah; pesan Failure. |
| lib/pages/home_page.dart | lib/features/announcements/presentation/pages/home_page.dart | Pindah; baca provider. |
| lib/pages/announcement_page.dart | lib/features/announcements/presentation/pages/announcement_page.dart | Pindah; isi tetap. |
| lib/messaging/push_service.dart | lib/features/announcements/domain/... dan data/... | Pecah menjadi gateway, repository, use case, handlers; state menjadi provider. |
| lib/routes.dart | lib/routes.dart dan lib/core/format.dart | Pisah; routeFromMessage pindah ke core; AppRoutes dihapus. |
| lib/features/notes | - | Hapus. |
| lib/main.dart | lib/main.dart | Composition root. |

Catatan snapshot: riwayat commit acuan sebelum refactor adalah `b21e8ed` ("wip: week7 in progress") dan `bdc8ea1` ("feat: week7 initial push").

<img src="screenshots/p1-git-snapshot.png" width="480">

AI PROMPT CHALLENGE

1. Prompt AI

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

2. Output awal AI (ringkas)

Usulan awal memakai core/failures.dart dan core/format.dart, shared/network dan shared/storage, lalu dua fitur: auth dan announcements. Notes dihapus. File lama dipetakan: api_client/api_errors/token_store pindah ke shared; auth_repository dipecah menjadi entity + interface + implementasi; push_service dipecah menjadi gateway, repository, use case, dan handlers; token global serta pendingDeepLink diganti provider. Bagian yang ditandai over-engineering: use case untuk CRUD satu baris, AppError terpisah, model JSON untuk AuthSession, dan package DI tambahan. Use case dipertahankan hanya untuk Login dan SetupPush. Versi lengkap ada di docs/ai-challenge.md bagian B.

3. Tabel usulan vs keputusan final (ringkas)

| Usulan | Keputusan final | Alasan |
| --- | --- | --- |
| Use case Login dan SetupPush | Dipakai | Login punya aturan validasi; SetupPush menggabungkan dua repository. |
| Use case logout/isLoggedIn | Ditolak | CRUD satu baris; cukup repository langsung dari notifier. |
| AppError terpisah | Ditolak | Failure domain sudah cukup; UI hanya butuh message. |
| Model JSON AuthSession | Disederhanakan | Token disimpan sebagai dua string; belum ada JSON. |
| Date formatting di core/format.dart | Tidak berlaku | Belum ada tanggal yang ditampilkan. |
| pendingDeepLink global | Diganti provider | State UI reaktif; tap background isolate disimpan di secure storage. |
| dioProvider di shared | Dipakai dengan override refresh | Menghindari shared mengimpor fitur (siklik); refresh di-wire dari main. |
| Semua aksi lewat provider | Dipakai | Tidak ada widget yang membuat repository sendiri. |

4. AI Verification Checklist (lima poin)

1. Interface repository di domain, implementasi di data: ya. AuthRepository, DeviceRepository, PushGateway ada di domain; AuthRepositoryImpl, DeviceRepositoryImpl, FirebasePushGateway ada di data.
2. Domain bebas import Flutter/Dio/SQLite/Firebase: ya, hasil grep 0 (bagian Mini Project butir 2).
3. Tidak ada use case untuk tiap CRUD satu-baris: benar. Hanya Login dan SetupPush; logout dan isLoggedIn langsung ke repository.
4. Entity bebas mapping: ya. AuthSession dan DeviceRegistration tanpa mapping; hanya DeviceRegistrationModel.toJson() dan toEntity() di data.
5. DI terpusat dan widget tidak membuat repository: ya. Instansiasi hanya di auth_providers.dart dan push_providers.dart; pencarian `Repository\(|Dio\(BaseOptions` pada presentation 0.

HASIL REFACTORING CHALLENGE

1. Terapkan pola yang sama ke fitur kedua (auth atau announcements): entity + repository interface + impl + 1 use case + provider wiring.
Status: selesai untuk announcements. DeviceRegistration (entity), DeviceRepository dan PushGateway (interface), DeviceRepositoryImpl dan FirebasePushGateway (impl), SetupPush (use case), push_providers (wiring), HomePage dan AnnouncementPage (pages). Fitur auth juga lengkap.

2. Ekstrak formatting tanggal dan parsing rute ke fungsi murni di lib/core/format.dart agar bisa diuji tanpa widget.
Status: parsing rute selesai (routeFromMessage) dan helper token (shortToken) ikut dipindah. Formatting tanggal tidak berlaku karena campus_notify belum menampilkan tanggal; saya tidak membuat fungsi tanpa pemakaian.

3. Pindahkan semua exception mentah menjadi Failure yang ramah pengguna sebelum mencapai UI; UI hanya menerima message.
Status: selesai untuk alur login dan push. AuthRepositoryImpl mengembalikan record dengan AuthFailure; LoginPage hanya menampilkan String message dari notifier. DeviceRepositoryImpl memetakan DioException menjadi NetworkFailure; api_client membersihkan sesi bila refresh gagal. Tidak ada `Exception:` yang sengaja ditampilkan di UI.

HASIL

Tiga pencarian sterilitas sesudah refactor: 0 temuan (teks dan gambar di Mini Project butir 2). Interface berada di domain, implementasi di data, mapping hanya di DeviceRegistrationModel, dan widget tidak menginstansiasi repository. Kode lama sudah dihapus: lib/data, lib/messaging, lib/pages, lib/providers, dan lib/features/notes tidak ada lagi.

<img src="screenshots/after-grep-1.png" width="600">

<img src="screenshots/after-grep-2.png" width="600">

<img src="screenshots/after-grep-3.png" width="600">

<img src="screenshots/after-struktur.png" width="400">

HASIL TEST

flutter analyze: No issues found! (ran in 7.1s)

flutter test: 37 test lulus, All tests passed!

<img src="screenshots/after-test.png" width="600">

REFLEKSI

1) Mengapa interface repository harus tinggal di domain, bukan di data? Apa yang rusak bila dibalik?
  Domain adalah pemilik aturan bisnis dan kontrak yang dibutuhkan use case. Bila interface diletakkan di data, domain harus mengimpor data untuk mengetahui tipe kontraknya, sehingga arah dependensi terbalik: domain menjadi tahu Dio, SQLite, atau Firebase. Akibatnya use case tidak bisa diuji tanpa infrastruktur, implementasi palsu harus meniru detail data, dan mengganti backend memaksa perubahan di domain. Pada project ini AuthRepository dan DeviceRepository tetap di domain, sementara AuthRepositoryImpl dan DeviceRepositoryImpl di data; grep domain membuktikan tidak ada impor Flutter, Dio, SQLite, atau Firebase.

2) Kapan use case benar-benar dibutuhkan, dan kapan repository langsung ke notifier sudah cukup?
  Use case dibutuhkan saat ada aturan bisnis yang harus diuji terpisah, saat operasi menggabungkan lebih dari satu repository, atau saat urutan langkah harus konsisten. Login memvalidasi email dan kata sandi sebelum memanggil repository; SetupPush menggabungkan PushGateway dan DeviceRepository dengan urutan izin, token, deduplikasi, POST, lalu subscribe. Sebaliknya logout dan isLoggedIn hanya satu panggilan tanpa aturan tambahan, jadi repository langsung ke notifier lebih jujur dan tidak menambah file kosong.

3) Apa biaya over-engineering (use case per CRUD satu-baris) bagi tim kecil? Kapan biayanya sepadan?
  Biayanya adalah lebih banyak file dan lapisan yang harus dibuka untuk memahami satu aksi, nama kelas yang mirip, duplikasi test, dan waktu review yang habis untuk upacara struktur rather than perilaku. Untuk tim kecil dengan CRUD sederhana, biaya itu sering lebih besar daripada manfaatnya. Biaya menjadi sepadan ketika aturan bisnis sering berubah, ada beberapa klien atau tim, operasi melibatkan beberapa sumber data, atau konsistensi urutan langkah dan audit menjadi penting. Pada tugas ini komprominya: dua use case yang punya aturan nyata, sisanya repository langsung.

4) Bagian mana dari usulan AI yang Anda tolak atau sederhanakan, dan mengapa?
  Saya menolak use case untuk logout dan isLoggedIn karena hanya meneruskan satu panggilan tanpa aturan bisnis, menghapus AppError karena Failure domain sudah cukup untuk UI, dan tidak membuat model JSON untuk AuthSession karena token disimpan langsung sebagai dua string di secure storage. Saya menyederhanakan format tanggal menjadi tidak berlaku karena campus_notify belum menampilkan tanggal di UI sehingga tidak menambah kode mati. Saya juga memilih seam tokenRefresherProvider yang di-override dari main agar layer shared tidak mengimpor fitur auth dan menghindari ketergantungan siklik.
