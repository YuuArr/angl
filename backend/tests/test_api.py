from fastapi.testclient import TestClient

from app.config import Settings
from app.errors import AnalyzerQuotaError, AnalyzerUnavailableError
from app.main import create_app
from tests.conftest import FakeAnalyzer, make_jpeg


def _post(client: TestClient, data: bytes, mode: str = "landscape", **headers):
    return client.post(
        "/v1/analyze",
        files={"image": ("photo.jpg", data, "image/jpeg")},
        data={"mode": mode},
        headers=headers,
    )


def test_health_is_ok(client: TestClient):
    res = client.get("/health")

    assert res.status_code == 200
    assert res.json() == {"success": True, "data": {"status": "ok"}, "error": None}


def test_analyze_returns_the_analysis_in_an_envelope(client: TestClient, fake: FakeAnalyzer):
    res = _post(client, make_jpeg())

    assert res.status_code == 200
    body = res.json()
    assert body["success"] is True
    assert body["error"] is None
    assert body["data"]["score"] == 72
    assert body["data"]["suggestions"][0]["rule"] == "rule_of_thirds"
    assert body["data"]["crop"] == {"x": 0.1, "y": 0.0, "w": 0.8, "h": 0.9}
    assert fake.calls[0][1] == "landscape"


def test_image_is_shrunk_before_it_reaches_the_ai(client: TestClient, fake: FakeAnalyzer):
    _post(client, make_jpeg(4000, 3000))

    from io import BytesIO

    from PIL import Image

    sent = Image.open(BytesIO(fake.calls[0][0]))
    assert max(sent.size) <= 1024
    assert sent.format == "JPEG"


def test_unknown_mode_is_rejected(client: TestClient):
    res = _post(client, make_jpeg(), mode="selfie-drone")

    assert res.status_code == 422
    assert res.json()["success"] is False


def test_file_that_is_not_an_image_is_rejected(client: TestClient):
    res = _post(client, b"bukan gambar sama sekali")

    assert res.status_code == 415
    assert res.json()["success"] is False
    assert res.json()["error"]


def test_too_large_upload_is_rejected(fake: FakeAnalyzer):
    settings = Settings(gemini_api_key="test", max_upload_bytes=1000, app_token=None)
    client = TestClient(create_app(settings=settings, analyzer=fake))

    res = _post(client, make_jpeg())

    assert res.status_code == 413
    assert fake.calls == []


def test_app_token_is_required_when_configured(fake: FakeAnalyzer):
    settings = Settings(gemini_api_key="test", app_token="rahasia")
    client = TestClient(create_app(settings=settings, analyzer=fake))

    assert _post(client, make_jpeg()).status_code == 401
    assert _post(client, make_jpeg(), **{"X-Angl-Token": "salah"}).status_code == 401
    assert _post(client, make_jpeg(), **{"X-Angl-Token": "rahasia"}).status_code == 200


def test_requests_over_the_rate_limit_get_429(fake: FakeAnalyzer):
    settings = Settings(gemini_api_key="test", rate_per_minute=2, app_token=None)
    client = TestClient(create_app(settings=settings, analyzer=fake))

    codes = [_post(client, make_jpeg()).status_code for _ in range(3)]

    assert codes == [200, 200, 429]


def test_ai_quota_error_becomes_503_with_a_friendly_message(settings: Settings):
    client = TestClient(
        create_app(settings=settings, analyzer=FakeAnalyzer(error=AnalyzerQuotaError()))
    )

    res = _post(client, make_jpeg())

    assert res.status_code == 503
    assert "kuota" in res.json()["error"].lower()


def test_ai_failure_becomes_502_without_leaking_details(settings: Settings):
    client = TestClient(
        create_app(
            settings=settings,
            analyzer=FakeAnalyzer(error=AnalyzerUnavailableError("stacktrace rahasia")),
        )
    )

    res = _post(client, make_jpeg())

    assert res.status_code == 502
    assert "rahasia" not in res.json()["error"]


def test_preflight_from_allowed_web_origin_allows_token_header():
    from app.config import Settings
    from app.main import create_app
    from tests.conftest import FakeAnalyzer

    settings = Settings(gemini_api_key="k", cors_origins=("https://yuuarr.github.io",))
    client = TestClient(create_app(settings, FakeAnalyzer()))

    res = client.options(
        "/v1/analyze",
        headers={
            "Origin": "https://yuuarr.github.io",
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "x-angl-token",
        },
    )

    assert res.status_code == 200
    assert res.headers["access-control-allow-origin"] == "https://yuuarr.github.io"
