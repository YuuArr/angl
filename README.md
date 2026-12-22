# Angl — find your best angle

Angl adalah kamera dengan pelatih foto di dalamnya. Aplikasi ini membantu orang yang
belum terlatih menemukan sudut, komposisi, dan pose terbaik, baik saat memotret
orang lain, memotret diri sendiri dengan tripod, maupun memotret pemandangan.

> Status: **Tahap 2 — pemandu pose dengan skor kecocokan dan jepret otomatis.**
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
| CI / build APK | GitHub Actions |
| Deteksi pose | Google ML Kit Pose Detection (di HP, offline) |
| Rencana: backend | Supabase (PostgreSQL, Auth, Storage) |
| Rencana: AI analisis | Python FastAPI + Gemini API |

## Struktur kode

```
lib/
├── main.dart                       # Titik masuk aplikasi, tema
└── features/
    ├── camera/                     # Layar kamera dan tombol-tombolnya
    ├── composition/                # Jenis garis bantu, geometri, painter
    ├── horizon/                    # Rumus kemiringan, stream sensor, widget
    └── pose/                       # Kerangka, pencocokan, contoh pose, ML Kit
test/                               # Unit test dan widget test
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
