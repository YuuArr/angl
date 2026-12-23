# Angl — find your best angle

Angl adalah kamera dengan pelatih foto di dalamnya. Aplikasi ini membantu orang yang
belum terlatih menemukan sudut, komposisi, dan pose terbaik, baik saat memotret
orang lain, memotret diri sendiri dengan tripod, maupun memotret pemandangan.

> Status: **Tahap 5 — spot foto Bandung, riwayat analisis, dan versi web.**
>
> Versi web: https://yuuarr.github.io/angl/
> Rencana lengkap ada di [docs/SPEC.md](docs/SPEC.md).

## Fitur saat ini

- Preview kamera belakang dan depan, jepret, simpan ke album **Angl** di galeri
- Garis bantu komposisi: rule of thirds, golden ratio, diagonal, simetri
- Penjelasan singkat setiap garis bantu (tombol `?`)
- Penanda horizon dari akselerometer: garis tetap sejajar horizon sungguhan,
  berubah hijau saat HP lurus, bekerja dalam posisi tegak maupun menyamping
- **Mode Pose:** pilih contoh pose (7 pose bawaan), bayangan pose menempel di
  badan orang yang difoto, skor kecocokan 0–100%, dan saran seperti
  "Angkat lengan kanan" atau "Tekuk lutut kiri". Tombol balik membuat pose
  bisa dilakukan dengan sisi tubuh yang lain
- **Jepret otomatis** saat skor di atas 90% selama 0,8 detik
- **Mode Sendiri** untuk selfie atau HP di tripod:
  - saran pose dibacakan dengan suara Bahasa Indonesia, jadi layar tidak perlu dilihat
  - pilihan "Tunggu pose": hitung mundur baru mulai setelah pose cocok
  - hitung mundur 3, 5, atau 10 detik dengan suara ("Tiga, dua, satu")
  - jepret beruntun 3 foto, lalu hanya foto paling tajam yang disimpan
    (dinilai dengan variansi Laplacian)

- **Analisis AI** (tombol ✨ di kiri tombol jepret): foto dinilai oleh
  Google Gemini lewat server Angl. Hasilnya skor estetika 0–100, hal yang
  sudah bagus, saran perbaikan per aturan fotografi, dan kotak potong
  yang disarankan. Versi crop bisa langsung disimpan dalam resolusi penuh.
  Butuh server, lihat [docs/DEPLOY.md](docs/DEPLOY.md)

- **Spot foto Bandung** (menu ⋮ di kamera): 10 tempat di kota dan alam,
  lengkap dengan jam terbaik, gaya foto yang cocok, tips komposisi, dan
  tombol Buka di Google Maps
- **Riwayat analisis** (menu ⋮): hasil analisis tersimpan di HP, bisa
  dibuka lagi tanpa internet, dan bisa dihapus satu per satu atau semua
- **Versi web** (https://yuuarr.github.io/angl/): unggah foto untuk dinilai
  AI dan lihat spot Bandung dari browser. Kamera dan pose hanya ada di Android

### Cara kerja pencocokan pose

Google ML Kit mendeteksi 13 titik tubuh di HP, tanpa internet. Setiap lengan
atas, lengan bawah, paha, dan betis diukur sebagai sudut terhadap sumbu badan
(pinggul ke bahu). Karena memakai sudut, skor tidak berubah walaupun orangnya
jauh, dekat, atau kameranya miring. Bagian dengan selisih sudut terbesar jadi
saran utama, dan lengan atas atau paha diperbaiki lebih dulu sebelum siku atau
lutut.

## Coba di HP Android

1. Buka halaman [Releases → latest](https://github.com/YuuArr/angl/releases/tag/latest) dari HP.
2. Unduh `angl.apk`, lalu pasang. Izinkan "instal dari sumber tidak dikenal" bila diminta.
3. Setiap build baru ditandatangani dengan kunci berbeda. Hapus versi lama dulu
   sebelum memasang versi baru.

APK dibuat otomatis oleh GitHub Actions setiap ada commit ke `main`.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Aplikasi mobile + web | Flutter (Dart) |
| Kamera | `camera` |
| Sensor kemiringan | `sensors_plus` |
| Simpan ke galeri | `gal` |
| Suara panduan | `flutter_tts` |
| Nilai ketajaman foto | `image` (variansi Laplacian, di isolate) |
| CI / build APK | GitHub Actions |
| Deteksi pose | Google ML Kit Pose Detection (di HP, offline) |
| Rencana: backend | Supabase (PostgreSQL, Auth, Storage) |
| Layanan AI | Python FastAPI + Gemini API (`backend/`), deploy ke Vercel |

## Struktur kode

```
lib/
├── main.dart                       # Titik masuk aplikasi, tema
└── features/
    ├── camera/                     # Layar kamera dan tombol-tombolnya
    ├── composition/                # Jenis garis bantu, geometri, painter
    ├── horizon/                    # Rumus kemiringan, stream sensor, widget
    ├── pose/                       # Kerangka, pencocokan, contoh pose, ML Kit
    ├── self_shoot/                 # Mode Sendiri: suara, hitung mundur, ketajaman
    ├── analysis/                   # Klien API, layar hasil analisis AI
    ├── history/                    # Riwayat analisis di HP
    └── spots/                      # Spot foto Bandung
lib/main_web.dart                   # Titik masuk versi web
lib/web/                            # Halaman khusus versi web
test/                               # Unit test dan widget test
backend/                            # Layanan analisis foto (FastAPI + Gemini)
```

Logika murni (geometri garis, rumus horizon, pencocokan pose, jepret otomatis) dipisah dari widget supaya bisa diuji
tanpa kamera atau sensor.

## Menjalankan secara lokal

Butuh [Flutter](https://docs.flutter.dev/get-started/install) 3.50 atau lebih baru.

```bash
flutter pub get
flutter test
flutter run
```

Fitur kamera dan sensor hanya bisa dicoba di HP sungguhan.
