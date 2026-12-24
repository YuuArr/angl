# Angl — find your best angle

<img src="assets/icon/icon.png" alt="Ikon Angl" width="96">

Angl adalah kamera dengan pelatih foto di dalamnya. Aplikasi ini membantu orang
yang belum terlatih menemukan sudut, komposisi, dan pose terbaik: saat memotret
orang lain, memotret diri sendiri dengan tripod, maupun memotret pemandangan.

- **Unduh APK Android:** [Releases](https://github.com/YuuArr/angl/releases)
- **Versi web:** https://yuuarr.github.io/angl/
- **Spesifikasi produk:** [docs/SPEC.md](docs/SPEC.md)
- **Catatan rilis:** [CHANGELOG.md](CHANGELOG.md)

**Dibuat oleh Yudis Jalu Wicaksono** ([GitHub](https://github.com/YuuArr)).
Dikembangkan dengan bantuan Claude (AI). Ide, desain produk, pengujian di
perangkat, dan keputusan akhir oleh Yudis Jalu Wicaksono.

| Analisis AI (web) | Spot foto Bandung | Belajar foto |
|---|---|---|
| ![Analisis](docs/screenshots/web-analisis.png) | ![Spot](docs/screenshots/web-spot.png) | ![Belajar](docs/screenshots/web-belajar.png) |

| Tutorial di kamera (aplikasi) | Belajar foto (aplikasi) |
| --- | --- |
| <img src="docs/screenshots/app-tutorial.png" width="280" alt="Tutorial di kamera"> | <img src="docs/screenshots/app-belajar.png" width="280" alt="Belajar foto"> |

## Masalah yang diselesaikan

Banyak orang kesulitan mengambil foto yang enak dilihat, padahal aturannya bisa
dipelajari: rule of thirds, horizon lurus, ruang di atas kepala, tidak memotong
badan di sendi, garis pengarah, dan sebagainya. Aplikasi kamera biasa tidak
memberi tahu apa yang salah. Angl memberi panduan langsung saat memotret, lalu
menilai hasilnya dengan AI.

## Fitur

**Kamera dan komposisi**
- Titik arah: target rule of thirds untuk mata, objek yang diketuk (dilacak
  dengan giroskop), atau horizon (dari kemiringan HP), dengan arahan geser HP
- Garis bantu rule of thirds, golden ratio, diagonal, simetri, spiral emas, dan segitiga emas, dengan
  penjelasan kapan dipakai
- Penanda horizon dari akselerometer, hijau saat HP lurus (toleransi 1°)

**Mode Pose** (memotret orang lain)
- 7 contoh pose. Bayangan pose menempel di badan orang yang difoto
- Deteksi 13 titik tubuh di HP dengan Google ML Kit, tanpa internet
- Skor kecocokan 0–100% dan saran seperti "Angkat lengan kanan"
- Jepret otomatis saat skor di atas 90% selama 0,8 detik

**Mode Sendiri** (selfie atau tripod)
- Saran pose dibacakan dengan suara Bahasa Indonesia
- Hitung mundur 3, 5, atau 10 detik, bisa menunggu pose cocok dulu
- Jepret beruntun 3 foto, lalu hanya yang paling tajam disimpan

**Analisis AI** (tombol ✨)
- Skor estetika 0–100, hal yang sudah bagus, dan saran per aturan fotografi
- Kotak potong yang disarankan; versi crop disimpan dalam resolusi penuh
- Setiap saran bisa diketuk untuk membuka materi belajarnya
- Hasil tersimpan di **Riwayat** di HP

**Spot foto Bandung dan Belajar** (menu ⋮)
- 10 spot di kota dan alam dengan jam terbaik, tips komposisi, dan tombol
  Buka di Google Maps
- 25 materi aturan fotografi dalam 5 kategori, masing-masing dengan
  tutorial langsung di kamera: kartu langkah dengan animasi contoh, cek
  otomatis (HP lurus, objek atau horizon pas di titik sepertiga), lalu
  ambil foto dan nilai dengan AI
- Setiap materi, garis bantu, dan pose diberi label tingkat bukti
  (didukung riset, bukti campuran, atau tradisi fotografi) dengan daftar
  pustaka di halaman "Sumber & riset"

**Versi web**: analisis foto dari unggahan, spot Bandung, dan materi belajar.

## Arsitektur

```mermaid
flowchart LR
  subgraph HP["Aplikasi Android (Flutter)"]
    CAM[Kamera + garis bantu] --> MLK[ML Kit Pose<br/>di HP, offline]
    MLK --> MATCH[Pencocokan pose<br/>sudut tubuh]
    CAM --> PREP[Perkecil foto<br/>buang EXIF/GPS]
    HIST[(Riwayat<br/>di HP)]
  end
  WEB["Versi web (Flutter web)<br/>GitHub Pages"] --> API
  PREP --> API["Angl API (FastAPI)<br/>Vercel"]
  API --> GEM[Google Gemini]
  API --> HIST
```

Alur analisis: foto diperkecil dan dibuang metadatanya di HP, dikirim ke API,
lalu API memeriksa token dan batas permintaan, memvalidasi gambar, dan meminta
Gemini menjawab dalam skema JSON yang ketat. Jawaban divalidasi ulang dengan
Pydantic sebelum dikirim ke aplikasi. Kunci API Gemini hanya ada di server.

### Cara kerja pencocokan pose

Setiap lengan atas, lengan bawah, paha, dan betis diukur sebagai sudut terhadap
sumbu badan (pinggul ke bahu). Karena memakai sudut, skor tidak berubah walaupun
orangnya jauh, dekat, atau kameranya miring. Bagian dengan selisih terbesar jadi
saran utama, dan lengan atas atau paha diperbaiki lebih dulu sebelum siku atau
lutut.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Mobile + web | Flutter 3.50 (Dart), Material 3 |
| Kamera dan sensor | `camera`, `sensors_plus` |
| Deteksi pose | Google ML Kit Pose Detection (di HP) |
| Suara | `flutter_tts` |
| Olah gambar | `image` (resize, crop, variansi Laplacian, di isolate) |
| Backend | Python 3.13, FastAPI, Pydantic, Pillow |
| AI | Google Gemini (structured output) |
| Hosting | Vercel (API), GitHub Pages (web), GitHub Releases (APK) |
| CI/CD | GitHub Actions: format, analyze, test, coverage, build, rilis |

## Kualitas

- 114 test Flutter (unit dan widget) dan 42 test backend
- Coverage Flutter 88% di luar kode yang butuh kamera sungguhan;
  coverage backend 94%. CI gagal bila di bawah 80% (Flutter) atau 85% (backend)
- `flutter analyze` tanpa peringatan, format dicek di CI

## Struktur kode

```
lib/
├── main.dart                 # Aplikasi Android
├── main_web.dart             # Versi web
├── features/
│   ├── camera/               # Layar kamera dan tombol-tombolnya
│   ├── composition/          # Garis bantu
│   ├── horizon/              # Rumus kemiringan dan widget horizon
│   ├── pose/                 # Kerangka, pencocokan, contoh pose, ML Kit
│   ├── self_shoot/           # Suara, hitung mundur, ketajaman
│   ├── analysis/             # Klien API, persiapan foto, layar hasil
│   ├── history/              # Riwayat analisis di HP
│   ├── spots/                # Spot foto Bandung
│   └── learn/                # Materi aturan fotografi
└── web/                      # Halaman khusus versi web
test/                         # Unit test dan widget test
backend/                      # API analisis foto (FastAPI + Gemini)
docs/                         # Spesifikasi, panduan deploy, naskah demo
```

Logika murni (geometri, rumus horizon, pencocokan pose, penyimpanan riwayat)
dipisah dari widget supaya bisa diuji tanpa kamera atau sensor.

## Pasang di HP Android

1. Buka [Releases](https://github.com/YuuArr/angl/releases) dari HP, unduh APK
   versi terbaru, lalu pasang. Izinkan "instal dari sumber tidak dikenal".
2. Hapus versi lama dulu sebelum memasang versi baru (lihat Keterbatasan).

## Menjalankan sendiri

```bash
flutter pub get
flutter test
flutter run
```

Server AI: lihat [backend/README.md](backend/README.md) dan
[docs/DEPLOY.md](docs/DEPLOY.md).

## Keterbatasan

- APK ditandatangani dengan kunci berbeda di setiap build, jadi versi lama
  harus dihapus sebelum memasang versi baru
- Pembatas permintaan API berjalan per instance server; pelindung kuota utama
  adalah batas dari Google
- Token aplikasi tertanam di APK dan situs web, jadi hanya menyaring permintaan
  iseng, bukan pengaman sungguhan
- Belum ada akun pengguna; riwayat hanya tersimpan di HP

## Lisensi

[MIT](LICENSE)
