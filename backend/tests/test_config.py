import pytest

from app.config import DEFAULT_MODEL, Settings


def test_missing_api_key_gives_a_clear_error(monkeypatch):
    monkeypatch.delenv("GEMINI_API_KEY", raising=False)

    with pytest.raises(RuntimeError, match="GEMINI_API_KEY"):
        Settings.from_env()


def test_reads_values_from_the_environment(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "k")
    monkeypatch.setenv("RATE_PER_MINUTE", "4")
    monkeypatch.setenv("CORS_ORIGINS", "https://a.example, https://b.example")
    monkeypatch.delenv("GEMINI_MODEL", raising=False)

    s = Settings.from_env()

    assert s.gemini_model == DEFAULT_MODEL
    assert s.rate_per_minute == 4
    assert s.cors_origins == ("https://a.example", "https://b.example")


def test_bad_number_is_reported(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "k")
    monkeypatch.setenv("RATE_PER_MINUTE", "banyak")

    with pytest.raises(ValueError, match="RATE_PER_MINUTE"):
        Settings.from_env()


def test_cors_defaults_to_the_project_web_page(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "k")
    monkeypatch.delenv("CORS_ORIGINS", raising=False)

    assert Settings.from_env().cors_origins == ("https://yuuarr.github.io",)


def test_cors_can_be_turned_off_with_an_empty_value(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "k")
    monkeypatch.setenv("CORS_ORIGINS", "")

    assert Settings.from_env().cors_origins == ()
