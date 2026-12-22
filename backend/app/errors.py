"""Kesalahan yang dipetakan ke respons HTTP yang ramah."""


class InvalidImageError(ValueError):
    """File bukan gambar JPEG, PNG, atau WebP yang bisa dibaca."""


class AnalyzerQuotaError(RuntimeError):
    """Kuota layanan AI habis (biasanya batas paket gratis)."""


class AnalyzerUnavailableError(RuntimeError):
    """Layanan AI gagal atau memberi jawaban yang tidak bisa dipakai."""
