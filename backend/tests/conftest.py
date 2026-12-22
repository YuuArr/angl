import io

import pytest
from fastapi.testclient import TestClient
from PIL import Image

from app.config import Settings
from app.main import create_app
from app.schemas import Analysis, Crop, Suggestion


class FakeAnalyzer:
    """Analyzer palsu: mencatat panggilan dan mengembalikan hasil tetap."""

    def __init__(self, result: Analysis | None = None, error: Exception | None = None):
        self.calls: list[tuple[bytes, str]] = []
        self.result = result or Analysis(
            score=72,
            summary="Komposisi sudah cukup baik.",
            strengths=["Horizon lurus"],
            suggestions=[
                Suggestion(
                    rule="rule_of_thirds",
                    message="Geser objek utama ke garis sepertiga kiri.",
                    priority=1,
                )
            ],
            crop=Crop(x=0.1, y=0.0, w=0.8, h=0.9),
        )
        self.error = error

    async def analyze(self, jpeg: bytes, mode: str) -> Analysis:
        self.calls.append((jpeg, mode))
        if self.error:
            raise self.error
        return self.result


def make_jpeg(width: int = 1200, height: int = 900, fmt: str = "JPEG") -> bytes:
    buf = io.BytesIO()
    Image.new("RGB", (width, height), (120, 160, 200)).save(buf, format=fmt)
    return buf.getvalue()


@pytest.fixture
def fake() -> FakeAnalyzer:
    return FakeAnalyzer()


@pytest.fixture
def settings() -> Settings:
    return Settings(gemini_api_key="test", rate_per_minute=100, app_token=None)


@pytest.fixture
def client(fake: FakeAnalyzer, settings: Settings) -> TestClient:
    return TestClient(create_app(settings=settings, analyzer=fake))
