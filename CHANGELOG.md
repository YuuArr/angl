# Catatan Rilis

## [1.6.0] - 2026-12-24

### Baru
- Deteksi objek otomatis di mode Komposisi (kamera belakang): ML Kit
  Object Detection, berjalan di HP tanpa internet, menemukan objek utama
  dan melacaknya dari gambar. Titik arah langsung mengarahkannya ke titik
  sepertiga terdekat, lengkap dengan kategorinya (Makanan, Tanaman,
  Barang, Pakaian, Tempat). Tidak perlu mengetuk layar lagi
  - Urutan acuan: objek yang diketuk, wajah, objek terdeteksi, lalu horizon
  - Langkah tutorial "objek di titik sepertiga" juga terpenuhi oleh objek
    yang terdeteksi otomatis
- Peringatan blur di semua mode:
  - "HP goyang": giroskop mendeteksi HP berputar lebih dari 0,5 rad/s
    selama 0,3 detik
  - "Gambar buram": ketajaman bagian tengah gambar (ragam Laplacian)
    turun di bawah 40% dari puncaknya 2 detik terakhir, selama 0,6 detik.
    Pemandangan polos yang memang sedikit detailnya tidak dinilai

### Diubah
- Stream kamera kini selalu berjalan selama kamera terbuka, supaya
  peringatan blur tetap aktif. Deteksi pose tetap hanya berjalan bila
  mode atau titik arah memerlukannya

## [1.5.2] - 2026-12-24

### Diubah
- Halaman Tentang di aplikasi dan web serta README kini hanya mencantumkan
  nama pembuat

## [1.5.1] - 2026-12-24

### Baru
- Halaman "Tentang Angl" di menu ⋮ kamera berisi nama pembuat (Yudis Jalu
  Wicaksono), tautan GitHub, dan Sumber & riset
- Nama pembuat juga tampil di halaman Tentang versi web, README, dan
  LICENSE

## [1.5.0] - 2026-12-24

### Baru
- Setiap materi belajar, garis bantu, dan contoh pose kini diberi label
  tingkat bukti: "Didukung riset", "Bukti campuran", atau "Tradisi
  fotografi", dengan catatan singkat tentang apa kata riset
- Halaman "Sumber & riset" berisi arti tiap label dan daftar pustaka
  bernomor (17 sumber: jurnal, makalah konferensi, dan tinjauan riset)
  dengan ringkasan temuan dan tautan DOI. Buka dari tombol di halaman
  Belajar foto atau dari "Lihat sumber" di tiap materi

### Diubah
- Klaim yang tidak didukung riset dikoreksi:
  - Rule of thirds: tidak lagi disebut membuat foto "lebih hidup". Riset
    menemukan aturan ini jarang dipakai di foto berkualitas, dan objek
    tunggal di tengah juga disukai
  - Jumlah ganjil: eksperimen besar tidak menemukan bukti bahwa ganjil
    lebih disukai
  - Golden ratio: tidak lagi disebut "lebih seimbang dan alami"
  - Harmoni warna: warna bertetangga paling harmonis menurut riset;
    warna berseberangan memberi kontras, belum tentu harmonis
  - Pose: "terlihat ramping" dan "lipat tangan terlihat percaya diri"
    diganti dengan penjelasan yang sesuai riset postur
- Analisis AI tidak lagi mengurangi skor karena objek di tengah, dan
  menyebut rule of thirds, golden ratio, serta jumlah ganjil hanya
  sebagai variasi

## [1.4.1] - 2026-12-24

### Diperbaiki
- Nama garis bantu di bar atas kamera tidak lagi terpotong ("S…") di layar
  HP. Tombol bar atas dirapatkan, dan nama garis mengecil sendiri bila
  ruangnya sempit atau ukuran font HP besar

## [1.4.0] - 2026-12-23

### Baru
- Tutorial langsung di kamera untuk 25 materi belajar. Buka Belajar foto,
  pilih materi, lalu ketuk "Mulai tutorial di kamera":
  - Kartu langkah 1/4, 2/4, dan seterusnya muncul di atas kamera, lengkap
    dengan animasi contoh gerakan
  - Langkah dicek otomatis bila bisa: HP lurus, wajah terlihat, objek
    ditandai, objek atau horizon pas di titik sepertiga. Langkah lain
    memakai tombol "Sudah" atau "Lewati"
  - Langkah terakhir: ambil foto (tombol jepret menyala oranye), lalu
    pilih "Nilai dengan AI" atau belajar materi lain
- Materi belajar dikelompokkan per kategori: dasar komposisi, komposisi
  lanjutan, sudut dan perspektif, cahaya dan warna, foto orang

### Diubah
- Tampilan baru bergaya gelap sinematik dengan aksen oranye senja, di
  aplikasi dan web:
  - Kamera: tombol kaca buram, pratinjau bersudut bulat, pilihan mode
    berupa teks, tombol jepret baru, dan tombol analisis AI bergradasi
  - Belajar: kartu materi dengan ikon, halaman materi dengan bagian
    Kenapa dan Latihan bernomor
  - Web: bar atas dengan tab di layar lebar, halaman analisis, spot, dan
    Tentang yang baru

## [1.3.0] - 2026-12-23

### Baru
- Titik arah untuk pemandangan di mode Komposisi (kamera belakang):
  - Horizon otomatis: garis oranye menunjukkan perkiraan horizon dari
    kemiringan HP, garis putus-putus menunjukkan garis sepertiga tujuannya
  - Ketuk objek utama di layar untuk menandainya. Titiknya ikut bergeser
    saat HP digerakkan (dihitung dari giroskop) dan diarahkan ke titik
    rule of thirds terdekat. Tekan lama layar untuk menghapus tanda
  - Urutan acuan: objek yang diketuk, lalu wajah, lalu horizon

## [1.2.0] - 2026-12-23

### Baru
- Titik arah: lingkaran target di titik rule of thirds atas dan titik
  oranye di mata orang, dengan arahan seperti "Geser HP ke kiri". Saat
  mata pas di target, titik berubah hijau dan HP bergetar. Bisa
  dinyalakan atau dimatikan dengan tombol di bar atas, di semua mode

### Perbaikan
- Deteksi pose gagal dengan `NullPointerException`: R8 membuang komponen
  ML Kit yang dicari lewat refleksi. R8 sekarang dimatikan
- Kamera gagal dibuka (`IllegalArgumentException`) di sebagian HP: bila
  resolusi maksimum ditolak, kamera dicoba lagi dengan resolusi lebih
  rendah. Pesan error kamera sekarang menyertakan detailnya

## [1.1.0] - 2026-12-23

### Baru
- 12 aturan fotografi baru di Belajar dan saran AI: ruang kosong,
  keseimbangan visual, jumlah ganjil, pola, isi penuh bingkai, tinggi
  kamera, distorsi lensa, garis tegak, harmoni warna, kontras
  terang-gelap, objek menonjol, dan siluet
- Garis bantu Spiral emas dan Segitiga emas

### Perbaikan
- Deteksi pose gagal dengan `InputImageConverterError` di sebagian HP.
  Frame kamera NV21 yang barisnya diberi padding sekarang dirapatkan
  dulu sebelum dikirim ke ML Kit

## [1.0.1] - 2026-12-23

### Perbaikan
- Aplikasi langsung tertutup saat dibuka. Penyebabnya: R8 membuang
  konstruktor database WorkManager (Room). Aturan R8 ditambahkan
- Bila aplikasi crash di sisi Android, sekarang tampil layar laporan
  crash yang bisa disalin atau dibagikan, bukan langsung keluar

## [1.0.0] - 2026-12-23

Rilis pertama Angl.

### Kamera dan komposisi
- Garis bantu rule of thirds, golden ratio, diagonal, dan simetri
- Penanda horizon dari akselerometer
- Foto disimpan ke album Angl di galeri

### Mode Pose
- 7 contoh pose dengan bayangan yang menempel di badan orang
- Deteksi pose di HP dengan Google ML Kit, skor kecocokan, dan saran per bagian tubuh
- Jepret otomatis saat pose cocok

### Mode Sendiri
- Panduan suara Bahasa Indonesia, hitung mundur, dan tunggu pose
- Jepret beruntun dan simpan foto paling tajam

### Analisis AI
- Skor estetika, kelebihan, saran per aturan fotografi, dan potongan yang disarankan
- Simpan versi crop dalam resolusi penuh
- Riwayat analisis di HP
- Server FastAPI + Gemini di Vercel

### Spot, belajar, dan web
- 10 spot foto Bandung dengan tips dan tombol Google Maps
- 13 materi aturan fotografi, terhubung dengan saran AI
- Versi web di GitHub Pages
- Ikon aplikasi

### Catatan
- Hapus versi lama sebelum memasang APK ini, karena kunci tanda tangannya berbeda
