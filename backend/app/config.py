"""Pengaturan layanan, dibaca dari variabel environment."""

import os
from dataclasses import dataclass, field

# Versi web Angl di GitHub Pages. Isi CORS_ORIGINS kosong untuk mematikan.
DEFAULT_CORS_ORIGINS = "https://yuuarr.github.io"
DEFAULT_MODEL = "gemini-3.8-flash"


def _int_env(name: str, default: int) -> int:
    raw = os.environ.get(name)
    if raw is None or raw == "":
        return default
    try:
        return int(raw)
    except ValueError as e:
        raise ValueError(f"{name} harus berupa angka, bukan {raw!r}") from e


@dataclass(frozen=True)
class Settings:
    gemini_api_key: str
    gemini_model: str = DEFAULT_MODEL
    max_upload_bytes: int = 8 * 1024 * 1024
    max_image_side: int = 1024
    rate_per_minute: int = 10
    app_token: str | None = None
    trust_forwarded_for: bool = False
    cors_origins: tuple[str, ...] = field(default_factory=tuple)
    ai_timeout_seconds: int = 30

    @classmethod
    def from_env(cls) -> "Settings":
        key = os.environ.get("GEMINI_API_KEY", "").strip()
        if not key:
            raise RuntimeError(
                "GEMINI_API_KEY belum diatur. Buat kunci gratis di Google AI Studio, "
                "lalu simpan sebagai variabel environment di layanan hosting."
            )
        origins = os.environ.get("CORS_ORIGINS", DEFAULT_CORS_ORIGINS)
        return cls(
            gemini_api_key=key,
            gemini_model=os.environ.get("GEMINI_MODEL", DEFAULT_MODEL).strip() or DEFAULT_MODEL,
            max_upload_bytes=_int_env("MAX_UPLOAD_BYTES", 8 * 1024 * 1024),
            max_image_side=_int_env("MAX_IMAGE_SIDE", 1024),
            rate_per_minute=_int_env("RATE_PER_MINUTE", 10),
            app_token=os.environ.get("ANGL_APP_TOKEN") or None,
            trust_forwarded_for=os.environ.get("TRUST_FORWARDED_FOR", "") == "1",
            cors_origins=tuple(o.strip() for o in origins.split(",") if o.strip()),
            ai_timeout_seconds=_int_env("AI_TIMEOUT_SECONDS", 30),
        )
