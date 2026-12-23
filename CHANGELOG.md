# Catatan Rilis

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
