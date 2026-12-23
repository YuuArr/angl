# Memasang Layanan AI Angl (gratis)

Tombol **Analisis** di aplikasi butuh server kecil (`backend/`) yang meneruskan
foto ke Google Gemini. Panduan ini memakai **Vercel paket Hobby**, yang gratis
untuk proyek pribadi. Batas paket gratis bisa berubah, jadi cek ulang di
halaman layanannya.

> Jangan pernah menempel kunci API atau token di chat, kode, atau commit.
> Isi hanya di halaman pengaturan Vercel dan GitHub. Kalau kunci sempat
> tersebar, hapus di Google AI Studio dan buat yang baru.

## 1. Buat kunci Gemini API

1. Buka **aistudio.google.com**, masuk dengan akun Google.
2. Pilih **Get API key** > **Create API key**.
3. Salin kuncinya.

Di paket gratis, Google dapat memakai data yang dikirim untuk meningkatkan
layanannya. Server Angl sudah memperkecil foto dan membuang metadata
(termasuk lokasi GPS) sebelum dikirim.

## 2. Buat token aplikasi

Token ini dipakai aplikasi untuk "mengetuk pintu" server. Buat string acak
minimal 32 karakter, misalnya dengan password generator di HP atau browser.
Simpan sementara; dipakai di langkah 3 dan 4.

## 3. Pasang server di Vercel

1. Buka **vercel.com** > **Sign Up** > pilih **Hobby** > masuk dengan **GitHub**.
2. **Add New...** > **Project** > **Import** repository `YuuArr/angl`.
   Bila repo tidak muncul, klik **Adjust GitHub App Permissions** dan izinkan
   repo `angl`.
3. Di halaman konfigurasi:
   - **Root Directory**: klik **Edit**, pilih folder `backend`.
   - **Framework Preset**: biarkan terdeteksi (FastAPI) atau pilih **Other**.
   - Buka **Environment Variables**, tambahkan:

     | Name | Value |
     |---|---|
     | `GEMINI_API_KEY` | kunci dari langkah 1 |
     | `ANGL_APP_TOKEN` | token dari langkah 2 |
     | `TRUST_FORWARDED_FOR` | `1` |

4. Klik **Deploy**, tunggu sampai selesai.
5. Salin alamatnya, misalnya `https://angl-xxxx.vercel.app`.
6. Buka alamat itu ditambah `/health` di browser. Hasil yang benar:
   `{"success":true,"data":{"status":"ok"},"error":null}`

   Bila muncul `Server belum diatur: GEMINI_API_KEY ...`, kuncinya belum
   terisi. Isi di **Settings > Environment Variables**, lalu
   **Deployments** > titik tiga > **Redeploy**.

Setiap push ke `main` akan men-deploy ulang server secara otomatis.

Model AI bisa diganti lewat variabel `GEMINI_MODEL` (bawaan:
`gemini-3.8-flash`). Pilih model yang tersedia di paket gratis AI Studio.

## 4. Hubungkan aplikasi ke server

Di GitHub: **github.com/YuuArr/angl/settings/secrets/actions**.

1. Tab **Variables** > **New repository variable**:
   - Nama `ANGL_API_URL`, nilai alamat Vercel dari langkah 3
     (tanpa `/health`, tanpa garis miring di akhir).
2. Tab **Secrets** > **New repository secret**:
   - Nama `ANGL_APP_TOKEN`, nilai token dari langkah 2.
3. Tab **Actions** > **Build APK** > **Run workflow**.
   APK baru di halaman Releases sudah terhubung ke server.

`ANGL_APP_TOKEN` ikut tertanam di APK, jadi bukan rahasia sungguhan. Token ini
hanya menyaring permintaan iseng. Pembatas jumlah permintaan berjalan per
instance server (di Vercel bisa ada beberapa instance), jadi pelindung utama
kuota tetap batas dari Google.

## 5. Versi web di GitHub Pages

Sekali saja: buka **github.com/YuuArr/angl/settings/pages**, lalu di
**Build and deployment > Source** pilih **GitHub Actions**.

Setelah itu setiap push ke `main` menjalankan workflow **Web** dan memasang
situs di `https://yuuarr.github.io/angl/`. Server sudah mengizinkan alamat
ini lewat `CORS_ORIGINS` bawaan, jadi tidak ada variabel tambahan di Vercel.

## Alternatif: jalankan dengan Docker

`backend/Dockerfile` bisa dipakai di hosting lain yang mendukung Docker,
atau di laptop:

```bash
docker build -t angl-api backend
docker run -p 8000:8000 -e GEMINI_API_KEY=... angl-api
```

## Menjalankan test server di laptop (Windows)

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
python -m pytest -q
```
