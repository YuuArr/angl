# Angl Photo Analysis API

Layanan FastAPI yang menilai komposisi foto dengan Google Gemini.

## Endpoint

| Method | Path | Isi |
|---|---|---|
| GET | `/health` | Cek server hidup |
| POST | `/v1/analyze` | Form `image` (JPEG/PNG/WebP, maks 8 MB) dan `mode` (`landscape` atau `portrait`) |

Semua respons memakai amplop yang sama:

```json
{
  "success": true,
  "data": {
    "score": 72,
    "summary": "Komposisi sudah cukup baik.",
    "strengths": ["Horizon lurus"],
    "suggestions": [
      {"rule": "rule_of_thirds", "message": "Geser objek ke garis sepertiga kiri.", "priority": 1}
    ],
    "crop": {"x": 0.1, "y": 0.0, "w": 0.8, "h": 0.9}
  },
  "error": null
}
```

## Alur

1. Cek token aplikasi (opsional) dan pembatas permintaan per klien.
2. Foto dicek formatnya, diputar tegak, diperkecil ke 1024 px, dan
   metadatanya dibuang (termasuk lokasi GPS).
3. Gemini diminta menjawab JSON sesuai skema Pydantic `Analysis`.
4. Jawaban divalidasi. Kotak potong yang tidak masuk akal dibuang tanpa
   menggagalkan seluruh jawaban.

## Variabel environment

| Nama | Wajib | Bawaan |
|---|---|---|
| `GEMINI_API_KEY` | Ya | – |
| `GEMINI_MODEL` | Tidak | `gemini-3.8-flash` |
| `ANGL_APP_TOKEN` | Tidak | kosong (tanpa token) |
| `RATE_PER_MINUTE` | Tidak | `10` |
| `MAX_UPLOAD_BYTES` | Tidak | `8388608` |
| `MAX_IMAGE_SIDE` | Tidak | `1024` |
| `TRUST_FORWARDED_FOR` | Tidak | kosong; isi `1` di belakang proxy seperti Vercel |
| `CORS_ORIGINS` | Tidak | `https://yuuarr.github.io` (versi web); daftar dipisah koma, kosong untuk mematikan |
| `AI_TIMEOUT_SECONDS` | Tidak | `30` |

## Test

```bash
pip install -r requirements-dev.txt
python -m pytest -q
```

Test memakai analyzer palsu, jadi tidak butuh kunci API atau internet.

`app.main:app` adalah titik masuk untuk Vercel dan uvicorn. Bila
`GEMINI_API_KEY` kosong, server tetap hidup dan setiap permintaan menjawab
503 dengan penjelasan apa yang kurang.
Panduan pemasangan ada di [../docs/DEPLOY.md](../docs/DEPLOY.md).
