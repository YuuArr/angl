# Angl — find your best angle

Angl adalah kamera dengan pelatih foto di dalamnya. Aplikasi ini membantu orang yang
belum terlatih menemukan sudut, komposisi, dan pose terbaik, baik saat memotret
orang lain, memotret diri sendiri dengan tripod, maupun memotret pemandangan.

> Status: **Tahap 1 — kamera dasar, garis bantu komposisi, penanda horizon.**
> Rencana lengkap ada di [docs/SPEC.md](docs/SPEC.md).

## Fitur saat ini

- Preview kamera belakang dan depan, jepret, simpan ke album **Angl** di galeri
- Garis bantu komposisi: rule of thirds, golden ratio, diagonal, simetri
- Penjelasan singkat setiap garis bantu (tombol `?`)
- Penanda horizon dari akselerometer: garis tetap sejajar horizon sungguhan,
  berubah hijau saat HP lurus, bekerja dalam posisi tegak maupun menyamping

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
| Rencana: deteksi pose | Google ML Kit Pose Detection (di HP, offline) |
| Rencana: backend | Supabase (PostgreSQL, Auth, Storage) |
| Rencana: AI analisis | Python FastAPI + Gemini API |

## Struktur kode

```
lib/
├── main.dart                       # Titik masuk aplikasi, tema
└── features/
    ├── camera/                     # Layar kamera dan tombol-tombolnya
    ├── composition/                # Jenis garis bantu, geometri, painter
    └── horizon/                    # Rumus kemiringan, stream sensor, widget
test/                               # Unit test dan widget test
```

Logika murni (geometri garis, rumus horizon) dipisah dari widget supaya bisa diuji
tanpa kamera atau sensor.

## Menjalankan secara lokal

Butuh [Flutter](https://docs.flutter.dev/get-started/install) 3.50 atau lebih baru.

```bash
flutter pub get
flutter test
flutter run
```

Fitur kamera dan sensor hanya bisa dicoba di HP sungguhan.
