# Memasang Layanan AI Angl (gratis)

Tombol **Analisis** di aplikasi butuh server kecil (`backend/`) yang meneruskan
foto ke Google Gemini. Semua langkah di bawah memakai paket gratis.
Batas paket gratis bisa berubah, jadi cek ulang di halaman masing-masing layanan.

## 1. Buat kunci Gemini API

1. Buka Google AI Studio dan masuk dengan akun Google.
2. Pilih **Get API key**, lalu **Create API key**.
3. Salin kuncinya. **Jangan** tempel kunci ini di kode, chat, atau commit.

Catatan privasi: di paket gratis, Google dapat memakai data yang dikirim untuk
meningkatkan layanannya. Server Angl sudah memperkecil foto dan membuang
metadata (termasuk lokasi GPS) sebelum dikirim.

## 2. Pasang server di Render

1. Buat akun di Render, lalu hubungkan dengan GitHub.
2. Pilih **New > Blueprint**, lalu pilih repository `angl`.
   Render membaca `render.yaml` dan membuat layanan `angl-api`.
3. Saat diminta, isi `GEMINI_API_KEY` dengan kunci dari langkah 1.
   `ANGL_APP_TOKEN` dibuat otomatis oleh Render.
4. Tunggu build selesai, lalu buka `https://<nama-layanan>.onrender.com/health`.
   Hasilnya harus `{"success":true,"data":{"status":"ok"},"error":null}`.

Paket gratis Render "tidur" setelah lama tidak dipakai. Permintaan pertama
setelah tidur bisa butuh sekitar satu menit, dan aplikasi menampilkan pesan
"Server sedang bangun".

Model AI bisa diganti lewat variabel `GEMINI_MODEL` (bawaan:
`gemini-3.8-flash`). Pilih model yang tersedia di paket gratis AI Studio.

## 3. Hubungkan aplikasi ke server

Di GitHub: **Settings > Secrets and variables > Actions**.

1. Tab **Variables** > **New repository variable**:
   - Nama: `ANGL_API_URL`
   - Nilai: alamat Render, misalnya `https://angl-api.onrender.com`
2. Tab **Secrets** > **New repository secret**:
   - Nama: `ANGL_APP_TOKEN`
   - Nilai: salin dari Render > layanan `angl-api` > Environment > `ANGL_APP_TOKEN`
3. Buka tab **Actions** > **Build APK** > **Run workflow**.
   APK baru di halaman Releases sudah terhubung ke server.

`ANGL_APP_TOKEN` ikut tertanam di APK, jadi bukan rahasia sungguhan. Token ini
hanya menyaring permintaan iseng. Perlindungan utama tetap pembatas
10 permintaan per menit per alamat dan batas kuota dari Google.

## Menjalankan server di laptop (opsional)

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
python -m pytest -q
```

Untuk menjalankan server, set `GEMINI_API_KEY` di terminal lalu:

```bash
uvicorn app.main:create_app --factory --port 8000
```
