import importlib

from fastapi.testclient import TestClient

from tests.conftest import make_jpeg


def _reload_main(monkeypatch, key: str | None):
    if key is None:
        monkeypatch.delenv("GEMINI_API_KEY", raising=False)
    else:
        monkeypatch.setenv("GEMINI_API_KEY", key)
    import app.main

    return importlib.reload(app.main)


def test_module_level_app_exists_for_serverless_hosts(monkeypatch):
    main = _reload_main(monkeypatch, "dummy")

    res = TestClient(main.app).get("/health")

    assert res.status_code == 200
    assert res.json()["success"] is True


def test_without_api_key_the_server_starts_but_explains_what_is_missing(monkeypatch):
    main = _reload_main(monkeypatch, None)
    client = TestClient(main.app)

    health = client.get("/health")
    analyze = client.post(
        "/v1/analyze",
        files={"image": ("p.jpg", make_jpeg(), "image/jpeg")},
        data={"mode": "landscape"},
    )

    assert health.status_code == 503
    assert "GEMINI_API_KEY" in health.json()["error"]
    assert analyze.status_code == 503
    assert analyze.json()["success"] is False
