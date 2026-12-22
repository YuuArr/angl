"""Menyiapkan foto sebelum dikirim ke AI: dicek, diputar tegak, diperkecil,
dan semua metadata (termasuk lokasi GPS) dibuang."""

import io

from PIL import Image, ImageOps, UnidentifiedImageError

from app.errors import InvalidImageError

ALLOWED_FORMATS = {"JPEG", "PNG", "WEBP", "MPO"}
_JPEG_QUALITY = 85
# Batas piksel untuk mencegah "decompression bomb".
Image.MAX_IMAGE_PIXELS = 80_000_000


def prepare_image(data: bytes, max_side: int) -> bytes:
    try:
        with Image.open(io.BytesIO(data)) as probe:
            fmt = probe.format
            probe.verify()
        if fmt not in ALLOWED_FORMATS:
            raise InvalidImageError(f"format {fmt} tidak didukung")
        with Image.open(io.BytesIO(data)) as img:
            upright = ImageOps.exif_transpose(img)
            rgb = upright.convert("RGB")
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as e:
        raise InvalidImageError("file bukan gambar yang bisa dibaca") from e

    rgb.thumbnail((max_side, max_side), Image.Resampling.LANCZOS)
    out = io.BytesIO()
    # Disimpan ulang tanpa exif: metadata hilang.
    rgb.save(out, format="JPEG", quality=_JPEG_QUALITY, optimize=True)
    return out.getvalue()
