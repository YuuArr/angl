"""Bentuk data hasil analisis foto."""

from typing import Any, Literal

from pydantic import BaseModel, Field, field_validator, model_validator

Mode = Literal["landscape", "portrait"]

Rule = Literal[
    "rule_of_thirds",
    "horizon",
    "leading_lines",
    "framing",
    "depth",
    "symmetry",
    "sky_ground_ratio",
    "clean_background",
    "lighting",
    "headroom",
    "crop_joints",
    "subject_placement",
    "focus",
    "negative_space",
    "visual_balance",
    "rule_of_odds",
    "patterns",
    "fill_frame",
    "camera_height",
    "lens_distortion",
    "vertical_lines",
    "color_harmony",
    "tonal_contrast",
    "subject_separation",
    "silhouette",
    "other",
]
_RULES = set(Rule.__args__)  # type: ignore[attr-defined]

MAX_SUGGESTIONS = 5
MAX_STRENGTHS = 3
MAX_TEXT = 200
MIN_CROP_SIDE = 0.2
_EPS = 1e-6


def _trim(text: str) -> str:
    text = " ".join(text.split())
    return text if len(text) <= MAX_TEXT else text[: MAX_TEXT - 1].rstrip() + "…"


class Suggestion(BaseModel):
    rule: Rule = Field(description="Aturan fotografi yang dimaksud.")
    message: str = Field(description="Saran singkat dalam Bahasa Indonesia.")
    priority: int = Field(ge=1, le=3, description="1 paling penting, 3 paling kecil.")

    @field_validator("rule", mode="before")
    @classmethod
    def _known_rule(cls, v: Any) -> Any:
        return v if v in _RULES else "other"

    @field_validator("message")
    @classmethod
    def _short_message(cls, v: str) -> str:
        return _trim(v)


class Crop(BaseModel):
    """Kotak potong yang disarankan, dalam pecahan lebar dan tinggi foto."""

    x: float = Field(ge=0, le=1)
    y: float = Field(ge=0, le=1)
    w: float = Field(ge=MIN_CROP_SIDE, le=1)
    h: float = Field(ge=MIN_CROP_SIDE, le=1)

    @model_validator(mode="after")
    def _inside_photo(self) -> "Crop":
        if self.x + self.w > 1 + _EPS or self.y + self.h > 1 + _EPS:
            raise ValueError("kotak potong keluar dari foto")
        return self


class Analysis(BaseModel):
    score: int = Field(ge=0, le=100, description="Skor estetika 0-100.")
    summary: str = Field(description="Ringkasan satu kalimat.")
    strengths: list[str] = Field(description="Hal yang sudah bagus, paling banyak 3.")
    suggestions: list[Suggestion] = Field(description="Saran perbaikan, paling banyak 5.")
    crop: Crop | None = Field(description="Kotak potong yang lebih bagus, atau null.")

    @field_validator("summary")
    @classmethod
    def _short_summary(cls, v: str) -> str:
        return _trim(v)

    @field_validator("strengths")
    @classmethod
    def _few_strengths(cls, v: list[str]) -> list[str]:
        return [_trim(s) for s in v[:MAX_STRENGTHS]]

    @field_validator("suggestions")
    @classmethod
    def _top_suggestions(cls, v: list[Suggestion]) -> list[Suggestion]:
        return sorted(v, key=lambda s: s.priority)[:MAX_SUGGESTIONS]


class ApiResponse(BaseModel):
    success: bool
    data: Any | None = None
    error: str | None = None
