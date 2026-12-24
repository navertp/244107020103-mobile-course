LAPORAN OPTIMASI PERFORMA MINGGU 11 (BEFORE VS AFTER)

Perangkat uji: Android fisik M2006C3LI (OBINPVAUP7E6TCVW)
Mode uji: Flutter Profile Mode (`flutter run --profile -d OBINPVAUP7E6TCVW`)
Proyek: `11-week-11-performance-optimization/campus_notify`
Skenario uji identik: buka daftar pengumuman, 6x swipe scroll cepat naik-turun,
toggle bookmark, dan 5x navigasi buka detail `/pengumuman/:id` lalu kembali.

1. RINGKASAN PERBANDINGAN METRIK (BEFORE VS AFTER)

1.1 Keseluruhan Sesi (Startup + Scroll + Interaksi)

| Metrik | Before (Baseline) | After (Teroptimasi) | Perubahan |
| --- | --- | --- | --- |
| Total frame terekam | 69 frame | 175 frame | +153.6% throughput |
| UI Thread rata-rata | 8.90 ms | 4.48 ms | -49.7% |
| UI Thread p90 | 13.72 ms | 7.87 ms | -42.6% |
| Raster Thread rata-rata | 35.47 ms | 12.83 ms | -63.8% (di bawah 16.67 ms) |
| Raster Thread p90 | 57.06 ms | 13.41 ms | -76.5% |
| Raster Thread maksimum | 249.54 ms | 122.72 ms | -50.8% |
| Total Frame Span rata-rata | 66.58 ms | 22.29 ms | -66.5% |
| Jank (> 16.67 ms) | 61/69 (88.4%) | 13/175 (7.4%) | -81.0 poin persen |
| Severe jank (> 33.33 ms) | 20/69 (29.0%) | 7/175 (4.0%) | -25.0 poin persen |

1.2 Steady-State Scroll (Mengabaikan 15 Frame Awal Cold Startup)

| Metrik Scroll | Before (n=54) | After (n=160) | Perubahan |
| --- | --- | --- | --- |
| UI Thread rata-rata | 7.45 ms | 3.54 ms | -52.5% |
| Raster Thread rata-rata | 34.30 ms | 11.66 ms | -66.0% |
| Raster Thread p90 | 52.00 ms | 12.98 ms | -75.0% |
| Jank (> 16.67 ms) | 54/54 (100.0%) | 9/160 (5.6%) | -94.4 poin persen |
| Severe jank (> 33.33 ms) | 14/54 (25.9%) | 3/160 (1.9%) | -24.0 poin persen |

2. OPTIMASI YANG DITERAPKAN DAN ALASAN PEMILIHAN

1. `ListView.builder` + Pagination Infinite Scroll (20 item/halaman)
   Mengganti `ListView(children: [...])` yang membangun 200 kartu sekaligus
   menjadi `ListView.builder` dengan `ScrollController` dan `loadNextPage()`
   ketika jarak ke bawah <= 250 px. Menghilangkan beban layout awal berlebihan.

2. `const` Constructor + Ekstrak Widget Modular
   Memecah kartu ke `AnnouncementCard`, `_CategoryBadge`, `_BookmarkButton`,
   `_HeaderTitle`, dan `_TokenHeader` dengan konstruktor `const` agar subtree
   statis tidak ikut dibangun ulang.

3. `RepaintBoundary` + Permukaan Ringan (`Card.outlined`)
   Menghapus `Opacity(opacity: 0.99)` offscreen saveLayer dan double `BoxShadow`
   blur besar, diganti `Card.outlined` yang dibungkus `RepaintBoundary`.
   Menurunkan Raster Thread p90 dari 57.06 ms menjadi 13.41 ms (-76.5%).

4. Riverpod `select(...)` untuk Isolasi Rebuild
   `_HeaderTitle` hanya memantau `bookmarkedIds.length` dan `_BookmarkButton`
   hanya memantau `bookmarkedIds.contains(announcementId)`. Terbukti melalui
   widget test `performance_optimization_test.dart`: toggle bookmark kartu #1
   menjaga jumlah build kartu #1 dan #2 tetap 1 (0 rebuild kartu lain).

5. Caching Repository Stale-While-Revalidate
   `AnnouncementRepositoryImpl` menyimpan cache per halaman (`_pageCache`).
   Permintaan ulang halaman yang sama langsung dilayani dari cache (`cacheHits`),
   dan saat `forceRefresh` gagal offline, repository jatuh kembali ke cache
   terakhir tanpa error.

6. Pembatasan `imageCache` dan Disposal Resource
   `PaintingBinding.instance.imageCache` dibatasi 100 entri / 30 MB di `main.dart`,
   serta `_scrollController.removeListener` + `dispose()` dijalankan di
   `HomePage.dispose()`.

3. PROFILING MEMORI & TRADE-OFF

- Pengukuran `dumpsys meminfo com.example.campus_notify`:
  * Baseline (69 frame, tanpa RepaintBoundary cache): Total PSS 109.1 MB
  * After scroll (175 frame dengan RepaintBoundary + cache halaman): Total PSS 150.4 MB
  * After 5x navigasi detail `/pengumuman/:id` lalu kembali: Total PSS 159.2 MB
    (selisih +8.8 MB stabil, tidak ada lonjakan linear memory leak; `_scrollController`
    ter-dispose bersih).
- Trade-off nyata: penggunaan `RepaintBoundary` dan cache lokal menaikkan
  footprint permukaan raster/memori sekitar ~41 MB, tetapi memangkas waktu
  rasterisasi p90 sebesar 76.5% dan menurunkan jank saat scroll dari 100%
  menjadi 5.6%.

4. VERIFIKASI MESIN & PENGUJIAN

- `flutter analyze`: No issues found!
- `dart format --set-exit-if-changed lib test`: 0 files changed
- `flutter test`: seluruh suite (termasuk 4 test baru pada
  `test/performance_optimization_test.dart`) lulus 100%.
