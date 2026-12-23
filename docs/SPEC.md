# Angl — Spesifikasi Produk

## 1. Masalah

Menemukan sudut foto yang bagus, baik untuk orang maupun pemandangan, sulit bagi
orang yang tidak terlatih fotografi. Hasilnya sering miring, objek terpotong di
sendi, horizon di tengah, atau pose kaku. Aturan fotografi sebenarnya bisa
dipelajari, tapi jarang ada yang mengajarkannya langsung saat sedang memotret.

## 2. Solusi

Kamera yang memberi saran secara real-time dan menjelaskan alasannya, supaya
pengguna lama-lama terlatih sendiri.

## 3. Pengguna

- Orang yang memotret teman atau keluarga dan ingin hasilnya lebih estetik
- Orang yang memotret diri sendiri dengan tripod atau kamera depan
- Orang yang memotret pemandangan atau spot wisata, khususnya di Bandung

Penguji awal: keluarga dan teman dekat (Android).

## 4. Mode

### Mode Potret (memotret orang lain)
- Bayangan pose di layar + skor kecocokan dari titik sendi
- Saran framing: jangan potong di sendi, headroom, lead room, rule of thirds
- Saran posisi pemotret: tinggi kamera dan sudut

### Mode Sendiri (selfie / tripod)
- Panduan di layar untuk kamera depan
- Panduan suara untuk kamera belakang di tripod
- Jepret otomatis saat pose cocok, jepret beruntun, pilih foto paling tajam
  (pemeriksaan mata terbuka belum ada; butuh deteksi wajah)

### Mode Pemandangan
- Real-time: garis bantu, horizon, rasio langit dan tanah
- Tombol "Analisis": AI memberi saran komposisi dan kotak crop
- Info golden hour di lokasi pengguna (belum dibuat)

## 5. Aturan fotografi yang dipakai

| Aturan | Cara cek | Internet |
|---|---|---|
| Rule of thirds | Posisi objek vs garis sepertiga | Tidak |
| Horizon lurus | Akselerometer | Tidak |
| Headroom | Titik sendi kepala vs tepi atas | Tidak |
| Jangan potong di sendi | Tepi frame vs titik sendi | Tidak |
| Lead room | Arah hadap wajah | Tidak |
| Sudut kamera | Sensor + titik sendi | Tidak |
| Simetri | Sebaran objek | Sebagian |
| Leading lines, framing, kedalaman | AI | Ya |
| Background bersih | AI | Ya |
| Pencahayaan | Kecerahan + posisi matahari | Tidak |

Aturan adalah saran, bukan paksaan. Setiap saran punya penjelasan "kenapa?".

## 6. Arsitektur

```
HP (Flutter)
 ├─ Kamera + ML Kit Pose (offline)
 ├─ Sensor (horizon)
 └─ HTTP ──> Layanan AI (FastAPI, Python) ──> Gemini API
       └──> Supabase (Auth, PostgreSQL, Storage)
Web (Flutter web): galeri pose, peta spot
```

Model AI besar tidak diunduh ke HP. Hanya model kecil ML Kit yang berjalan di HP.

## 7. Tahap pengerjaan

| Tahap | Isi | Status |
|---|---|---|
| 1 | Kamera dasar, garis bantu, horizon, simpan ke galeri, CI build APK | Selesai (perlu uji di HP) |
| 2 | Deteksi pose (ML Kit), skor kecocokan, jepret otomatis | Selesai (perlu uji di HP) |
| 3 | Mode sendiri + panduan suara | Selesai (perlu uji di HP) |
| 4 | Layanan AI: analisis pemandangan, skor estetika | Selesai (perlu server, lihat DEPLOY.md) |
| 5 | Spot Bandung, riwayat di HP, versi web | Selesai (perlu uji di HP) |
| 6 | Belajar, test lanjutan, ikon, rilis v1.0.0 | Selesai; video demo direkam pemilik (docs/DEMO.md) |
| Nanti | Akun dan koleksi pose bersama (Supabase) | Ditunda, belum dibutuhkan penguji |

## 8. Biaya

Target Rp0: Flutter, ML Kit, Supabase paket gratis, Vercel Hobby
paket gratis, Gemini paket gratis, distribusi APK lewat GitHub Releases.
Batas paket gratis dicek ulang saat tiap layanan mulai dipakai.

## 9. Privasi

- Foto hanya dikirim ke server saat pengguna menekan "Analisis".
- Contoh pose dibuat sendiri. Yang disimpan hanya titik sendi, bukan foto orang.
