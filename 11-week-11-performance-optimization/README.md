TUJUAN

Mengukur, menganalisis, dan mengoptimalkan performa aplikasi Flutter campus_notify secara terukur dalam Profile Mode pada perangkat Android fisik (OBINPVAUP7E6TCVW). Fokus utamanya adalah membandingkan metrik frame time UI Thread, Raster Thread, jank, dan penggunaan memori sebelum (baseline) dan sesudah menerapkan optimasi lazy loading, pagination, const widget, RepaintBoundary, Riverpod select, caching Stale-While-Revalidate, serta pembatasan imageCache.

FITUR UTAMA

- Daftar 200 pengumuman kampus dengan lazy loading ListView.builder dan pagination infinite scroll (20 item per halaman)
- Kartu pengumuman modular (AnnouncementCard) dengan konstruktor const, permukaan ringan Card.outlined, dan RepaintBoundary untuk isolasi rasterisasi GPU
- Isolasi widget rebuild memakai Riverpod select() pada penghitung simpanan AppBar dan tombol bookmark per kartu
- Repository pengumuman dengan caching Stale-While-Revalidate per halaman dan fallback cache saat offline
- Pembatasan memori imageCache (maksimal 100 entri dan 30 MB) serta disposal ScrollController yang bersih
- Pencatatan frame timing nyata via SchedulerBinding di Profile Mode dan toggle Performance Overlay (--dart-define=PERF_OVERLAY=true)

STACK TEKNOLOGI

- Flutter dan Dart (Profile Mode AOT)
- flutter_riverpod
- go_router
- dio
- flutter_secure_storage
- firebase_core, firebase_messaging, flutter_local_notifications
- Flutter Performance Overlay, SchedulerBinding timings, dan Android dumpsys meminfo

CARA MENJALANKAN

1. Buka terminal dan masuk ke direktori project (cd 11-week-11-performance-optimization/campus_notify)
2. Unduh dependensi package (flutter pub get)
3. Jalankan dalam Profile Mode dengan Performance Overlay (flutter run --profile --dart-define=PERF_OVERLAY=true)
4. Jalankan normal tanpa overlay (flutter run)
5. Periksa kualitas kode (flutter analyze) dan format (dart format --set-exit-if-changed lib test)
6. Jalankan seluruh pengujian (flutter test)

MINI PROJECT

Optimasi performa project campus_notify dengan pengukuran before vs after di Profile Mode pada perangkat Android fisik (M2006C3LI / OBINPVAUP7E6TCVW):

1. Baseline profiling (BEFORE optimasi) dan identifikasi masalah di docs/performance-findings.md.

Pada kondisi awal, daftar 200 pengumuman memakai ListView(children: [...]) yang membangun seluruh kartu sekaligus, tanpa const, dengan Opacity(0.99) serta double BoxShadow blur besar tanpa RepaintBoundary, tanpa cache repository, dan ref.watch penuh pada seluruh halaman. Hasil profiling Profile Mode menunjukkan 88.4% frame mengalami jank (> 16.67 ms), 100% frame jank saat scroll steady-state, Raster Thread rata-rata 35.47 ms (maks 249.54 ms), dan UI Thread puncak 105.94 ms.

![Performance Overlay di Android sebelum optimasi](screenshots/w11-before-overlay.png)

![Grafik frame time Profile Mode sebelum optimasi](screenshots/before-profile.png)

2. Penerapan 6 teknik optimasi performa dan verifikasi profiling (AFTER optimasi) di docs/performance-report.md.

Optimasi yang diterapkan: (1) ListView.builder + pagination infinite scroll 20 item per halaman, (2) const constructor + ekstrak widget AnnouncementCard, _CategoryBadge, _BookmarkButton, _HeaderTitle, _TokenHeader, (3) RepaintBoundary + Card.outlined menggantikan Opacity dan double BoxShadow, (4) Riverpod select() untuk mengisolasi rebuild tombol bookmark, (5) caching Stale-While-Revalidate per halaman pada AnnouncementRepositoryImpl, dan (6) batas imageCache 30 MB + disposal ScrollController.

Setelah optimasi pada skenario scroll yang identik, Raster Thread rata-rata turun 63.8% (dari 35.47 ms menjadi 12.83 ms, di bawah budget 16.67 ms), UI Thread rata-rata turun 49.7% (dari 8.90 ms menjadi 4.48 ms), dan jank saat scroll turun drastis dari 100.0% menjadi 5.6%.

![Performance Overlay di Android sesudah optimasi](screenshots/w11-after-overlay.png)

![Grafik frame time Profile Mode sesudah optimasi](screenshots/after-profile.png)

3. Tabel perbandingan metrik performa before vs after dan hasil memory profiling.

| Metrik (Profile Mode) | Before (Baseline) | After (Teroptimasi) | Perubahan |
| --- | --- | --- | --- |
| Total frame terekam | 69 frame | 175 frame | +153.6% throughput |
| UI Thread rata-rata (keseluruhan) | 8.90 ms | 4.48 ms | -49.7% |
| UI Thread rata-rata (scroll) | 7.45 ms | 3.54 ms | -52.5% |
| Raster Thread rata-rata (keseluruhan) | 35.47 ms | 12.83 ms | -63.8% |
| Raster Thread p90 (scroll) | 52.00 ms | 12.98 ms | -75.0% |
| Raster Thread maksimum | 249.54 ms | 122.72 ms | -50.8% |
| Jank > 16.67 ms (keseluruhan) | 61/69 (88.4%) | 13/175 (7.4%) | -81.0 poin persen |
| Jank > 16.67 ms (scroll steady) | 54/54 (100.0%) | 9/160 (5.6%) | -94.4 poin persen |
| Memori Total PSS (5x nav detail-back) | 109.1 MB | 150.4 MB -> 159.2 MB | +8.8 MB stabil, 0 leak |

![Ringkasan perbandingan metrik dan profiling memori](screenshots/w11-memory-comparison.png)

4. Bukti mesin hijau: flutter analyze, dart format, dan flutter test lulus tanpa error.

![Hasil analyze, format, dan 41 test lulus](screenshots/w11-mesin-hijau.png)

5. Struktur folder portfolio 11-week-11-performance-optimization/ berisi campus_notify/ (lib/, test/), docs/performance-findings.md, docs/performance-report.md, screenshots/, dan README.md.

HASIL TEST

```text
flutter analyze -> No issues found!
dart format --set-exit-if-changed lib test -> Formatted 35 files (0 changed).
flutter test -> 00:03 +41: All tests passed!
```

Rincian 41 test yang lulus:
- test/performance_optimization_test.dart: 4 test (Stale-While-Revalidate cache hit, offline cache fallback, pagination 20 item per halaman + guard akhir daftar, dan widget test pembuktian Riverpod select tidak memicu rebuild kartu lain)
- test/auth_push_test.dart: 29 test
- test/login_test.dart: 3 test
- test/setup_push_test.dart: 4 test
- test/widget_test.dart: 1 test placeholder

REFLEKSI

Optimasi mana yang memberikan dampak terbesar dan mengapa?

  Kombinasi penghapusan Opacity offscreen saveLayer + double BoxShadow berat dengan RepaintBoundary + Card.outlined serta peralihan ke ListView.builder berpaginasi memberikan dampak terbesar. Pada baseline, bottleneck paling dominan berada di Raster Thread (rata-rata 35.47 ms, p90 52.00 ms saat scroll) karena GPU harus merasterisasi lapisan blur dan saveLayer berulang untuk kartu yang di-build serentak. Setelah dioptimasi, Raster Thread p90 turun 75.0% menjadi 12.98 ms dan jank saat scroll turun dari 100% menjadi 5.6%.

Bagaimana Anda memverifikasi bahwa optimasi benar-benar bekerja (bukan placebo)?

  Verifikasi dilakukan dengan dua bukti objektif. Pertama, pengukuran perangkat nyata pada Mode Profile (flutter run --profile -d OBINPVAUP7E6TCVW) dengan skenario scroll identik menggunakan perekaman SchedulerBinding frame timings, Performance Overlay, dan adb dumpsys meminfo sebelum dan sesudah perubahan. Kedua, pengujian otomatis pada test/performance_optimization_test.dart yang secara deterministik menghitung jumlah pemanggilan build kartu (memastikan toggle bookmark kartu #1 tidak me-rebuild kartu #2) serta menghitung networkCalls vs cacheHits pada repository.

Trade-off apa yang Anda hadapi (misalnya kompleksitas kode vs performa)?

  Ada dua trade-off utama. Pertama, memecah widget menjadi kelas terpisah dan memakai Riverpod select() menambah jumlah kelas kecil yang harus dirawat dibanding satu method build monolitik. Kedua, penggunaan RepaintBoundary dan cache halaman lokal menaikkan konsumsi memori PSS dari 109.1 MB menjadi sekitar 150.4 MB karena permukaan raster di-cache oleh GPU, tetapi trade-off tersebut sangat sepadan untuk memangkas jank scroll dari 100% menjadi 5.6% dan menjaga memori tetap stabil pada 5x navigasi.

Kapan sebaiknya optimasi premature dihindari?

  Optimasi premature sebaiknya dihindari sebelum fitur berjalan benar dan sebelum ada hasil profiling nyata yang menunjukkan bottleneck. Memasang RepaintBoundary di setiap widget kecil atau membangun lapisan cache rumit untuk daftar berjumlah 5 item justru memboroskan memori, memperumit kode, dan menyulitkan pemeliharaan tanpa keuntungan yang dirasakan pengguna. Aturan terbaik adalah ukur dulu di Profile Mode, identifikasi bottleneck teratas, optimasi seperlunya, lalu ukur ulang untuk membuktikan dampaknya.
