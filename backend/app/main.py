"""Layanan analisis foto Angl."""

import hmac
import logging

from fastapi import FastAPI, File, Form, Request, UploadFile
from fastapi.concurrency import run_in_threadpool
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.analyzer import Analyzer, GeminiAnalyzer
from app.config import Settings
from app.errors import AnalyzerQuotaError, AnalyzerUnavailableError, InvalidImageError
from app.images import prepare_image
from app.rate_limit import RateLimiter
from app.schemas import ApiResponse, Mode

log = logging.getLogger("angl")


def _fail(status: int, message: str) -> JSONResponse:
    return JSONResponse(
        status_code=status,
        content=ApiResponse(success=False, error=message).model_dump(),
    )


def _client_id(request: Request, settings: Settings) -> str:
    if settings.trust_forwarded_for:
        forwarded = request.headers.get("x-forwarded-for", "")
        if forwarded:
            return forwarded.split(",")[0].strip()
    return request.client.host if request.client else "unknown"


def create_app(settings: Settings | None = None, analyzer: Analyzer | None = None) -> FastAPI:
    settings = settings or Settings.from_env()
    analyzer = analyzer or GeminiAnalyzer(
        settings.gemini_api_key, settings.gemini_model, settings.ai_timeout_seconds
    )
    limiter = RateLimiter(settings.rate_per_minute)

    app = FastAPI(title="Angl Photo Analysis", version="1.0.0")
    if settings.cors_origins:
        app.add_middleware(
            CORSMiddleware,
            allow_origins=list(settings.cors_origins),
            allow_methods=["GET", "POST"],
            allow_headers=["X-Angl-Token"],
        )

    @app.exception_handler(RequestValidationError)
    async def _invalid_request(_: Request, exc: RequestValidationError) -> JSONResponse:
        return _fail(422, "Permintaan tidak valid. Kirim field 'image' dan 'mode'.")

    @app.exception_handler(StarletteHTTPException)
    async def _http_error(_: Request, exc: StarletteHTTPException) -> JSONResponse:
        return _fail(exc.status_code, str(exc.detail))

    @app.get("/health")
    async def health() -> dict:
        return ApiResponse(success=True, data={"status": "ok"}).model_dump()

    @app.post("/v1/analyze")
    async def analyze(
        request: Request,
        image: UploadFile = File(...),
        mode: Mode = Form("landscape"),
    ):
        if settings.app_token is not None:
            sent = request.headers.get("x-angl-token", "")
            if not hmac.compare_digest(sent, settings.app_token):
                return _fail(401, "Token aplikasi tidak valid.")

        if not limiter.allow(_client_id(request, settings)):
            return _fail(429, "Terlalu banyak permintaan. Coba lagi sebentar lagi.")

        data = await image.read(settings.max_upload_bytes + 1)
        if len(data) > settings.max_upload_bytes:
            return _fail(413, "Foto terlalu besar.")

        try:
            jpeg = await run_in_threadpool(prepare_image, data, settings.max_image_side)
        except InvalidImageError:
            return _fail(415, "File harus berupa foto JPEG, PNG, atau WebP.")

        try:
            result = await analyzer.analyze(jpeg, mode)
        except AnalyzerQuotaError:
            return _fail(503, "Kuota AI hari ini habis. Coba lagi nanti.")
        except AnalyzerUnavailableError as e:
            log.warning("analysis failed: %s", e)
            return _fail(502, "Layanan AI sedang bermasalah. Coba lagi.")

        return ApiResponse(success=True, data=result.model_dump()).model_dump()

    return app


def _unconfigured_app(reason: str) -> FastAPI:
    """Aplikasi pengganti saat pengaturan belum lengkap: server tetap hidup
    dan setiap permintaan menjelaskan apa yang kurang."""
    app = FastAPI(title="Angl Photo Analysis (belum diatur)")

    @app.api_route("/{path:path}", methods=["GET", "POST"])
    async def _not_ready(path: str) -> JSONResponse:
        return _fail(503, f"Server belum diatur: {reason}")

    return app


def _default_app() -> FastAPI:
    try:
        return create_app()
    except (RuntimeError, ValueError) as e:
        log.error("Angl API not configured: %s", e)
        return _unconfigured_app(str(e))


# Titik masuk untuk Vercel dan `uvicorn app.main:app`.
app = _default_app()
