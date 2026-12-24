AUDIT RIWAYAT GIT

Audit dilakukan pada repository portfolio `Pertemuan 1` (root git), karena ketiga
project Minggu 5-7 disalin ke folder Minggu 8 tanpa riwayat git sendiri.
Kondisi yang dicatat adalah kondisi sebelum ada perubahan kode dari sesi review
ini. Satu commit baseline `chore(week8): salin baseline project minggu 5-7`
(`fee0327`) dibuat lebih dulu agar ukuran PR bisa diukur, atas persetujuan
pemilik repository. Commit itu hanya menyalin 447 file yang sudah ada; tidak ada
kode yang diubah.

1. OUTPUT MENTAH

Perintah dan keluaran dijalankan dari root repository.

1.1 Riwayat sebelum perubahan (ujung riwayat `fee0327^`)

```
$ git log --oneline -15 fee0327^
b21e8ed wip: week7 in progress
bdc8ea1 feat: week7 initial push
7ee7f37 feat: week6 push
d82ed5e feat: week5 push
fb6a299 feat: week4 push
349158b Merge branch 'main' of https://github.com/navertp/244107020103-mobile-course
4e7fcbf feat: week3 push
f9764be push
52e19d9 Delete T1_244107020103_Evan_Raditya.ipynb
f6fa863 Created using Colab
0b6d6f9 chore: fix README and Screenshot
f8e806a chore: fix files structure
4bd0f6e feat: create week 1 Flutter profile app
```

Jumlah commit sebelum baseline: 13.

1.2 Branch sebelum bootstrap

```
$ git branch -a
* main
  remotes/origin/HEAD -> origin/main
  remotes/origin/main
```

Setelah bootstrap (dibuat hari ini untuk praktikum ini):

```
$ git branch -a
  develop
* feature/week8-mid-review
  main
  remotes/origin/HEAD -> origin/main
  remotes/origin/main
```

1.3 Status sebelum baseline

```
$ git status --short -- 08-week-8-mid-project-review
?? ./
```

Seluruh folder Minggu 8 (447 file) belum terlacak. Di luar folder Minggu 8 juga
ada pekerjaan Minggu 7 yang belum di-commit (rincian di temuan nomor 5).

1.4 Umur branch

```
$ git for-each-ref --sort=-committerdate \
    --format='%(refname:short) %(committerdate:short)' refs/heads refs/remotes
develop 2026-12-14
feature/week8-mid-review 2026-12-14
main 2026-11-16
origin 2026-10-24
origin/main 2026-10-24
```

1.5 Riwayat per tanggal

```
$ git log --format='%h %ad %s' --date=short -8 main
b21e8ed 2026-11-16 wip: week7 in progress
bdc8ea1 2026-10-24 feat: week7 initial push
7ee7f37 2026-10-23 feat: week6 push
d82ed5e 2026-10-19 feat: week5 push
fb6a299 2026-10-12 feat: week4 push
349158b 2026-09-21 Merge branch 'main' of https://github.com/navertp/244107020103-mobile-course
4e7fcbf 2026-09-21 feat: week3 push
f9764be 2026-09-14 push
```

2. MASALAH YANG DITEMUKAN

1. Commit langsung ke `main`. Seluruh 13 commit lama berada di satu garis
   `main`; sebelum hari ini tidak ada branch `develop` maupun `feature/*`.
   Akibatnya tidak ada gerbang review: perubahan masuk ke branch rilis tanpa PR.
   Bukti: bagian 1.2 dan 1.5.

2. Pesan commit tidak konvensional atau tidak informatif. Contoh nyata:
   `push`, `wip: week7 in progress`, `feat: week5 push`, `feat: week6 push`,
   `feat: week7 initial push`, `chore: fix README and Screenshot`.
   Pesan seperti ini tidak menjelaskan apa yang berubah, di fitur mana, dan apa
   buktinya, sehingga sulit direview dan di-revert.

3. Tipe commit tidak akurat. `chore: fix README and Screenshot` memakai tipe
   `chore` untuk perbaikan konten dokumentasi, dan `wip` bukan tipe baku.
   `Merge branch 'main' of ...` hanya menyebut asal branch tanpa konteks
   perubahan.

4. Commit terlalu gemuk dan mencampur banyak hal. Contoh:
   `f9764be push` menambah dashboard responsif, README, aset, dan konfigurasi
   sekaligus; `0b6d6f9` menambahkan 2349 baris `deviceStreaming.xml` bersama
   README dan screenshot. Satu commit seperti ini tidak bisa direview atau
   di-revert sebagian.

5. File tak terlacak yang seharusnya di-commit atau di-ignore. Sebelum baseline,
   447 file Minggu 8 belum terlacak (`?? ./`). Di luar folder Minggu 8 juga ada
   `07-week-7-clean-architecture/campus_notify_re/`, `docs/`, dan beberapa
   screenshot yang belum terlacak, serta `hs_err_pid49492.log` dan
   `replay_pid49492.log` di root repository. Semua itu tidak disentuh dalam
   sesi ini dan tidak ikut di-commit.

6. `main` tidak berada dalam kondisi siap rilis, padahal aturan Git Flow
   menyebut `main` selalu bisa dirilis. Ujung `main` justru
   `wip: week7 in progress`, dan working tree Minggu 7 masih menunjukkan
   penghapusan sebagian isi `campus_notify/`. Bukti: bagian 1.3 dan 1.5.

7. Branch berumur lebih dari satu minggu. `origin/main` terakhir bergerak
   2026-10-24 dan `main` 2026-11-16, sehingga keduanya lebih dari satu minggu
   tanpa commit pada saat audit (2026-12-14). Tidak ada branch fitur berumur
   panjang karena memang belum pernah ada branch fitur. Branch `develop` dan
   `feature/week8-mid-review` baru dibuat hari ini.

8. Baseline Minggu 8 masuk sebagai satu commit 447 file (20.001 baris). Untuk
   salinan awal ini wajar, tetapi bukan contoh commit yang baik untuk perubahan
   kode: tidak ada satu tujuan logis yang bisa direview. Commit ini dibuat hanya
   agar diff PR terukur, bukan sebagai teladan.

3. USULAN `.gitignore` (TIDAK DITERAPKAN)

Usulan saja, belum dijalankan. Tujuannya mencegah artefak lokal masuk commit:

```
# usulan tambahan di .gitignore root repository
hs_err_pid*.log
replay_pid*.log
**/.dart_tool/
**/build/
```

Catatan: `.gitignore` di tiap project Flutter sudah mengabaikan `build/` dan
`.dart_tool/`; usulan di atas hanya jaring pengaman di root. File `.log` di root
repository saat ini belum diabaikan. Tidak ada perubahan `.gitignore` yang
dilakukan pada sesi ini.

4. KESIMPULAN AUDIT

Riwayat lama tidak memenuhi disiplin branch, ukuran commit, dan kualitas pesan
commit. Perbaikan yang bisa dilakukan tanpa menulis ulang riwayat adalah:
memakai `develop` sebagai target PR, membuat branch `feature/*` pendek, menulis
pesan konvensional, dan menjaga PR di bawah 300 baris. Riwayat lama sengaja tidak
diubah (tidak ada rebase, amend, atau reset).
