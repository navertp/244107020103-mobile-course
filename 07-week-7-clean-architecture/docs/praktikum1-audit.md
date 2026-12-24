PRAKTIKUM 1: AUDIT STRUKTUR SEBELUM REFACTOR

Status: dokumen ini ditulis dari kondisi kode SEBELUM refactor, berdasarkan pembacaan isi setiap file di lib/ dan test/. Baseline dijalankan pada commit HEAD b21e8ed ("wip: week7 in progress"). Tidak ada commit baru yang dibuat selama pengerjaan.

CATATAN SNAPSHOT

Prompt menyebut commit snapshot "chore: snapshot before clean architecture". Riwayat git yang saya baca:

b21e8ed wip: week7 in progress
bdc8ea1 feat: week7 initial push
7ee7f37 feat: week6 push

Commit dengan pesan tersebut tidak ditemukan. Commit `b21e8ed` ("wip: week7 in progress") digunakan sebagai snapshot acuan sebelum refactor; bukti riwayat commit disimpan pada `screenshots/p1-git-snapshot.png`.

BASELINE (APA ADANYA)

flutter pub get: berhasil, "Got dependencies!" (30 paket punya versi lebih baru yang tidak kompatibel dengan constraint).

flutter analyze: 11 issues (6 error, 5 info), bukan bersih.
- 6 error: lib/features/notes/domain/entities/repositories/note_repository.dart, impor rusak ke ../../domain/entities/note.dart dan ../../../../core/failures.dart, sehingga Note dan Failure tidak dikenal.
- 3 info: unnecessary_underscores di lib/main.dart baris 25, 26, 40.
- 2 info: deprecated_member_use getToken/onTokenRefresh di lib/messaging/push_service.dart baris 191, 195.
Jumlah: 6 error + 5 info = 11.

flutter test: 26 test lulus, "All tests passed!" (25 test auth_push_test + 1 placeholder widget_test).

Baseline tidak diperbaiki pada tahap ini. Error stub notes baru hilang saat fitur notes dihapus pada tahap refactor.

A. TABEL FILE, LAYER, MASALAH

| File | Layer saat ini | Masalah |
| --- | --- | --- |
| lib/main.dart | composition root + presentation | container dan router berupa variabel global; bootstrap Firebase, notifikasi, auth listen, dan deep link bercampur; router dibuat dari container global; callback `(_, __)` memicu lint unnecessary_underscores. |
| lib/routes.dart | presentation/navigasi | Mencampur konstanta rute, fungsi murni routeFromMessage, dan kelas deprecated AppRoutes; routeFromMessage seharusnya di core; komentar banner ASCII dan emoji panah; tidak membuat router (router di main). |
| lib/core/failures.dart | domain/shared | Hanya LocalFailure dan NetworkFailure; belum ada AuthFailure; belum dipakai alur nyata mana pun. |
| lib/data/api_client.dart | data | buildApiClient tidak dipanggil siapa pun; menerima AuthRepository konkret (bukan callback refresh); hanya menangkap DioException saat refresh; komentar panjang. |
| lib/data/api_errors.dart | data | AppError menduplikasi konsep Failure di domain; pemetaan DioException hanya menjadi pesan/AppError, bukan Failure; banner komentar ASCII. |
| lib/data/auth_repository.dart | data + kontrak tercampur | Entity AuthSession, kontrak, dan implementasi dalam satu file; melempar Exception mentah; aturan validasi email/kata sandi berada di data; penyimpanan token dilakukan notifier, bukan repository. |
| lib/data/token_store.dart | data/infrastruktur | Isi layak, tetapi berada di folder data auth padahal dipakai lintas fitur; belum menyimpan token FCM. |
| lib/features/notes/domain/entities/note.dart | domain (stub) | Entity contoh jobsheet, bukan bagian campus_notify; saat ini tidak dipakai. |
| lib/features/notes/domain/entities/repositories/note_repository.dart | domain (stub) | Impor rusak (menyebabkan 6 error analyze); folder repositories berada di bawah entities; interface belum dipakai. |
| lib/messaging/push_service.dart | data + presentation + domain tercampur | 369 baris menangani izin, token, POST /devices, topik, local notification, background handler, navigasi, dan state UI; membuat Dio sendiri dan endpoint hardcoded; memakai FlutterSecureStorage langsung; fcmTokenNotifier dan pendingDeepLink global; shortToken dan parsing rute di file ini; banner ASCII; sulit diuji tanpa Firebase. |
| lib/pages/login_page.dart | presentation | Menampilkan `auth.error` mentah (Exception), bukan pesan Failure; tombol memanggil notifier (wajar), tetapi pesan error tidak ramah. |
| lib/pages/home_page.dart | presentation | Mengimpor messaging/push_service (infrastruktur) langsung; memanggil setupPush di initState; membaca ValueNotifier global; halaman bergantung pada detail implementasi push. |
| lib/pages/announcement_page.dart | presentation | Bersih; hanya menampilkan id dari path. Tidak ada masalah berarti. |
| lib/providers/auth_provider.dart | presentation (state) | Notifier mengorkestrasi repository + TokenStore + penyimpanan token (dua tanggung jawab); AuthRepository konkret; baris 7 menginstansiasi AuthRepository() (temuan pencarian 3). |
| test/auth_push_test.dart | test | Mengimpor routes.dart dan data/api_errors.dart; FakeTokenStore menduplikasi konsep TokenStore; belum menguji use case/repository interface; tetap berguna untuk fungsi murni. |
| test/widget_test.dart | test | Placeholder `expect(1 + 1, 2)`; tidak menguji apa pun, tetapi tetap dipertahankan agar tidak mengubah maksud. |

Temuan di luar tiga pencarian:
1. push_service.dart membuat Dio sendiri (`Dio(BaseOptions(...))`) dan memakai FlutterSecureStorage langsung, sehingga infrastruktur jaringan/storage tidak terpusat.
2. lib/pages/home_page.dart bergantung langsung ke lib/messaging/push_service.dart.
3. AuthNotifier mengorkestrasi AuthRepository dan TokenStore sekaligus.
4. auth_repository.dart menggabungkan entity, kontrak, dan implementasi.
5. buildApiClient tidak dipakai siapa pun (kode mati), padahal berisi logika refresh 401.
6. String rute dan helper murni tersebar: kRouteHome/login di routes.dart, routeFromMessage di routes.dart, shortToken di push_service.dart.
7. fcmTokenNotifier dan pendingDeepLink adalah variabel global yang dibaca UI dan handler.
8. Stub notes rusak dan tidak relevan dengan campus_notify.
9. main.dart memakai `(_, __)` yang memicu lint di Dart 3.13.

B. TIGA PENCARIAN PRAKTIKUM 1

Lingkungan: Windows PowerShell, rg tidak terpasang. Folder lib/widgets tidak ada, jadi hanya folder yang ada yang dicari.

Pencarian 1: widget menyentuh jaringan/database langsung

Perintah:
Get-ChildItem lib\pages -Recurse -Filter *.dart | Select-String -Pattern 'Dio\(|http\.|openDatabase|SharedPreferences\.getInstance|FlutterSecureStorage'

Output mentah:
(tidak ada output)

Jumlah temuan: 0.

Pencarian 2: logika bisnis/formatting di widget

Perintah:
Get-ChildItem lib\pages -Recurse -Filter *.dart | Select-String -Pattern 'DateFormat|jsonDecode|\.toIso8601String'

Output mentah:
(tidak ada output)

Jumlah temuan: 0.

Pencarian 3: instansiasi manual / DI bocor

Perintah:
Get-ChildItem lib\pages, lib\providers -Recurse -Filter *.dart | Select-String -Pattern 'Repository\(|Dio\(BaseOptions'

Output mentah:
lib\providers\auth_provider.dart:7:    Provider<AuthRepository>((ref) => AuthRepository());

Jumlah temuan: 1.

Catatan: hasil ini sama dengan hasil yang diberikan di prompt (0, 0, 1). Pencarian diulang sendiri sebelum folder lama dihapus.

C. DAFTAR ITEM REFACTOR

1. Pisahkan AuthSession menjadi entity domain, AuthRepository menjadi interface domain, dan AuthRepositoryImpl menjadi implementasi data.
2. Tambahkan AuthFailure dan pindahkan aturan validasi login ke use case Login.
3. Pindahkan api_client, api_errors, dan token_store ke shared/; ubah pemetaan DioException menjadi Failure; sentralkan Dio.
4. Pindahkan wiring auth ke presentation/providers/auth_providers.dart; notifier hanya memakai use case/repository.
5. Ubah LoginPage agar menampilkan pesan Failure, bukan exception mentah.
6. Pecah push_service.dart menjadi PushGateway, DeviceRepository, SetupPush (domain), FirebasePushGateway, DeviceRepositoryImpl, dan push_handlers (data).
7. Ganti fcmTokenNotifier dan pendingDeepLink dengan provider Riverpod; simpan rute background di secure storage karena isolate terpisah.
8. Pindahkan routeFromMessage dan shortToken ke lib/core/format.dart.
9. Bersihkan routes.dart: konstanta rute + createRouter(isLoggedIn, refreshListenable), hapus kelas AppRoutes.
10. Hapus stub lib/features/notes beserta isinya.
11. Jadikan main.dart composition root: container dan router lokal, override refresh token, bootstrap push.
12. Hapus file lama setelah isinya pindah: lib/data, lib/messaging, lib/pages, lib/providers.
13. Perbarui test/auth_push_test.dart dan tambah test/login_test.dart serta test/setup_push_test.dart.

D. POHON STRUKTUR TARGET

lib/
  core/
    failures.dart
    format.dart
  shared/
    network/
      api_client.dart
      api_errors.dart
    storage/
      token_store.dart
    providers.dart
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
test/
  login_test.dart
  setup_push_test.dart
  auth_push_test.dart
  widget_test.dart

E. KEPUTUSAN STRUKTUR YANG DIUSULKAN

campus_notify tidak memiliki fitur notes yang berjalan. Notes hanya contoh di jobsheet dan stub di project ini rusak. Pola yang sama diterapkan ke dua fitur nyata:

1. Fitur penuh: auth (entity, interface, implementasi, use case Login, provider, halaman).
2. Fitur kedua (Refactoring Challenge 1): announcements (push/FCM, token perangkat, deep link).

Use case hanya dipakai saat ada aturan bisnis atau lebih dari satu repository: Login (validasi) dan SetupPush (PushGateway + DeviceRepository). logout dan isLoggedIn langsung lewat repository dari notifier karena hanya satu baris. Alasan lengkap ada di docs/ai-challenge.md.
