TEMUAN PROFILING PERFORMA (BASELINE SEBELUM OPTIMASI)

Pengukuran dilakukan pada perangkat Android fisik M2006C3LI (OBINPVAUP7E6TCVW)
dalam Profile Mode (flutter run --profile -d OBINPVAUP7E6TCVW) dengan skenario
scroll cepat 6x, toggle bookmark, dan navigasi detail.

1. DATA BASELINE (SEBELUM OPTIMASI)

- Total frame terekam: 69 frame (54 frame steady-state scroll)
- UI Thread: avg 8.90 ms, p90 13.72 ms, max 105.94 ms
- Raster Thread: avg 35.47 ms, p90 57.06 ms, max 249.54 ms (overlay 249.2 ms)
- Total Frame Span: avg 66.58 ms, p90 105.66 ms, max 358.29 ms
- Jank (> 16.67 ms): 61 dari 69 frame (88.4% keseluruhan, 100.0% saat scroll)
- Severe jank (> 33.33 ms): 20 dari 69 frame (29.0%)
- Memori (dumpsys meminfo): Total PSS 109.1 MB (109.128 KB)

2. LIMA MASALAH BOTTLENECK YANG TERIDENTIFIKASI

1. Eager list tanpa lazy loading (`ListView(children: [...])`)
   Seluruh 200 kartu pengumuman dibangun sekaligus di awal meskipun hanya 4-5
   kartu yang terlihat di layar. Akibatnya lonjakan UI thread mencapai 105.94 ms
   saat pemuatan pertama.

2. Offscreen saveLayer dan rasterisasi berat pada setiap kartu
   Kombinasi `Opacity(opacity: 0.99)`, dua `BoxShadow` blur besar (16 & 24),
   dan `ClipRRect` tanpa `RepaintBoundary` membuat Raster Thread rata-rata
   35.47 ms (puncak 249.54 ms), jauh melampaui frame budget 16.67 ms (60 FPS).

3. Widget rebuild menyeluruh saat state bookmark berubah
   `HomePage.build()` memanggil `ref.watch(announcementFeedProvider)` di root
   tanpa `select()`, tanpa `const`, dan seluruh kartu dibangun inline dengan
   anonymous closure baru setiap frame. Satu klik bookmark me-rebuild seluruh
   200 item.

4. Tidak ada caching pada repository
   `AnnouncementRepositoryImpl.fetchAll()` selalu membangkitkan ulang seluruh
   200 item dengan simulasi latensi jaringan setiap kali `RefreshIndicator`
   atau tombol muat ulang ditekan.

5. Tidak ada pembatasan ukuran `imageCache` memori
   Batas cache gambar bawaan Flutter (100 MB / 1000 entri) belum disesuaikan
   untuk perangkat kelas entry-level (RAM terbatas), sehingga perlu dibatasi
   sekaligus memastikan seluruh `ScrollController` di-dispose bersih.
