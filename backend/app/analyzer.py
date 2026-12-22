"""Penilai foto memakai Gemini API."""

import json
import logging
from typing import Protocol

import httpx
from google import genai
from google.genai import errors as genai_errors
from google.genai import types
from pydantic import ValidationError

from app.errors import AnalyzerQuotaError, AnalyzerUnavailableError
from app.prompts import build_prompt
from app.schemas import Analysis

log = logging.getLogger(__name__)

_HTTP_TOO_MANY_REQUESTS = 429


class Analyzer(Protocol):
    async def analyze(self, jpeg: bytes, mode: str) -> Analysis: ...


def parse_analysis(text: str | None) -> Analysis:
    """Membaca jawaban JSON AI. Kotak potong yang tidak masuk akal dibuang,
    bukan membuat seluruh jawaban gagal."""
    if not text:
        raise AnalyzerUnavailableError("jawaban AI kosong")
    try:
        raw = json.loads(text)
    except json.JSONDecodeError as e:
        raise AnalyzerUnavailableError("jawaban AI bukan JSON") from e
    if not isinstance(raw, dict):
        raise AnalyzerUnavailableError("jawaban AI bukan objek JSON")
    try:
        return Analysis.model_validate(raw)
    except ValidationError:
        pass
    try:
        return Analysis.model_validate({**raw, "crop": None})
    except ValidationError as e:
        raise AnalyzerUnavailableError("jawaban AI tidak sesuai format") from e


class GeminiAnalyzer:
    def __init__(self, api_key: str, model: str, timeout_seconds: int):
        self._model = model
        self._client = genai.Client(
            api_key=api_key,
            http_options=types.HttpOptions(timeout=timeout_seconds * 1000),
        )

    async def analyze(self, jpeg: bytes, mode: str) -> Analysis:
        try:
            response = await self._client.aio.models.generate_content(
                model=self._model,
                contents=[
                    types.Part.from_bytes(data=jpeg, mime_type="image/jpeg"),
                    build_prompt(mode),
                ],
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    response_schema=Analysis,
                    temperature=0.4,
                ),
            )
        except genai_errors.APIError as e:
            log.warning("Gemini API error %s: %s", e.code, e)
            if e.code == _HTTP_TOO_MANY_REQUESTS:
                raise AnalyzerQuotaError() from e
            raise AnalyzerUnavailableError(f"Gemini error {e.code}") from e
        except httpx.HTTPError as e:
            log.warning("Gemini network error: %s", e)
            raise AnalyzerUnavailableError("jaringan ke Gemini gagal") from e
        return parse_analysis(response.text)
