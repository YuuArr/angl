import io

import pytest
from PIL import Image

from app.errors import InvalidImageError
from app.images import prepare_image
from tests.conftest import make_jpeg


def test_large_photo_is_resized_to_the_max_side():
    out = Image.open(io.BytesIO(prepare_image(make_jpeg(4000, 2000), max_side=1024)))

    assert out.size == (1024, 512)


def test_small_photo_keeps_its_size():
    out = Image.open(io.BytesIO(prepare_image(make_jpeg(800, 600), max_side=1024)))

    assert out.size == (800, 600)


def test_png_and_webp_are_accepted_and_become_jpeg():
    for fmt in ("PNG", "WEBP"):
        out = Image.open(io.BytesIO(prepare_image(make_jpeg(100, 100, fmt), max_side=1024)))
        assert out.format == "JPEG"


def test_metadata_such_as_location_is_removed():
    buf = io.BytesIO()
    exif = Image.Exif()
    exif[0x8825] = {2: (6, 54, 0)}  # GPS info
    exif[0x010F] = "Samsung"  # Make
    Image.new("RGB", (200, 100)).save(buf, format="JPEG", exif=exif)

    out = Image.open(io.BytesIO(prepare_image(buf.getvalue(), max_side=1024)))

    assert len(out.getexif()) == 0


def test_rotated_photo_is_turned_upright():
    buf = io.BytesIO()
    exif = Image.Exif()
    exif[0x0112] = 6  # Orientation: rotate 90 CW to display
    Image.new("RGB", (400, 200)).save(buf, format="JPEG", exif=exif)

    out = Image.open(io.BytesIO(prepare_image(buf.getvalue(), max_side=1024)))

    assert out.size == (200, 400)


def test_garbage_raises_invalid_image():
    with pytest.raises(InvalidImageError):
        prepare_image(b"\x00\x01garbage", max_side=1024)


def test_unsupported_format_raises_invalid_image():
    buf = io.BytesIO()
    Image.new("RGB", (10, 10)).save(buf, format="BMP")

    with pytest.raises(InvalidImageError):
        prepare_image(buf.getvalue(), max_side=1024)
